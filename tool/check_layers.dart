import 'dart:io';

/// Fails when a file imports from a layer it must not know about:
///
///     dart run tool/check_layers.dart
///
/// CI runs it on every pull request and on main. The layers are described in docs/TECHNICAL.md.
void main() {
  final files = {
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart'))
        file.path.replaceAll(r'\', '/').substring('lib/'.length): file.readAsStringSync(),
  };
  final violations = [for (final MapEntry(key: path, value: source) in files.entries) ...layerViolations(path, source)];
  if (violations.isEmpty) {
    stdout.writeln('Layers: ${files.length} files, no violations.');
    return;
  }
  violations.forEach(stderr.writeln);
  stderr.writeln('Layers: ${violations.length} violations.');
  exitCode = 1;
}

/// What each folder may import: folders of lib/, and `package:` or `dart:`
/// prefixes. `dart:` is always allowed.
const _allowed = <String, Set<String>>{
  'models': {'models'},
  'data': {'models'},
  'scene': {'models', 'scene'},
  'render': {'models', 'scene', 'render', 'data', 'theme', _material, _flutter},
  'services': {'models', 'services', 'package:http/', 'package:shared_preferences/', 'package:flutter/services.dart'},
  'platform': {'models', 'platform', 'package:flutter/foundation.dart', 'package:web/'},
  'state': {'models', 'scene', 'services', 'state', 'package:flutter/foundation.dart'},
  'theme': {'theme', _material, 'package:flutter/services.dart'},
  'l10n': {
    'models',
    'data',
    'theme',
    'l10n',
    _material,
    'package:flutter_localizations/',
    'package:flutter/',
    'package:intl/',
  },
  'utils': {'utils', 'l10n', _material, 'package:url_launcher/'},
  'widgets': {'models', 'scene', 'render', 'state', 'data', 'theme', 'utils', 'widgets', 'l10n', _material, _flutter},
  'screens': {'models', 'data', 'services', 'state', 'theme', 'utils', 'widgets', 'l10n', _material, _flutter},
};
const _material = 'package:material_ui/';
const _flutter = 'package:flutter/';

final _import = RegExp(r'''^(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);

/// The forbidden imports of one file. [path] is relative to lib/.
List<String> layerViolations(String path, String source) {
  // main.dart wires the layers together.
  if (!path.contains('/')) return const [];

  final folder = path.split('/').first;
  final allowed = _allowed[folder];
  if (allowed == null) return ['lib/$path is in a folder without rules: add it to tool/check_layers.dart.'];

  return [
    for (final match in _import.allMatches(source))
      if (!_isAllowed(match[1]!, allowed, from: path)) 'lib/$path imports ${match[1]}, which $folder/ must not use.',
  ];
}

bool _isAllowed(String import, Set<String> allowed, {required String from}) {
  const self = 'package:solar_system_flutter/';
  if (import.startsWith('dart:')) return true;
  if (import.startsWith('package:') && !import.startsWith(self)) return allowed.any(import.startsWith);
  final target = import.startsWith(self) ? import.substring(self.length) : Uri.parse(from).resolve(import).path;
  return allowed.contains(target.split('/').first);
}
