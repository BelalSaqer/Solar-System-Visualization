import 'dart:io';

/// The release web build:
///
///     dart run tool/build_web.dart
///
/// Anyone can read a web build, so this fails if the result contains something
/// that looks like an API key in any of its JavaScript, JSON or HTML files. Version 1 shipped its NASA key that way.
/// Arguments are passed on to `flutter build web --release`.
Future<void> main(List<String> args) async {
  final build = await Process.start(
    'flutter',
    ['build', 'web', '--release', ...args],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  exitCode = await build.exitCode;
  if (exitCode != 0) return;

  // The app's code, and everything else a browser can read as text.
  final found = <String, Set<String>>{};
  for (final file in Directory('build/web').listSync(recursive: true).whereType<File>()) {
    if (!_textFile.hasMatch(file.path)) continue;
    final keys = keysIn(file.readAsStringSync());
    if (keys.isNotEmpty) found[file.path] = keys;
  }
  if (found.isEmpty) {
    stdout.writeln('No API keys in the JavaScript and JSON files of build/web.');
    return;
  }
  // Not printed in full: CI logs can be public too.
  for (final MapEntry(key: path, value: keys) in found.entries) {
    stderr.writeln('$path contains what looks like an API key: ${[for (final k in keys) '${k.substring(0, 4)}…']}');
  }
  exitCode = 1;
}

final _textFile = RegExp(r'\.(m?js|json|html)$');

/// A string of exactly 40 letters and digits, with at least one digit, is what
/// NASA's keys look like. Google's start with AIza.
final _key = RegExp(r'''(?<=["'])(?:(?=[A-Za-z]*\d)[A-Za-z0-9]{40}|AIza[A-Za-z0-9_-]{35})(?=["'])''');

/// Git commit hashes, such as the Flutter engine's in flutter_bootstrap.js, have
/// the same length but only lowercase hex digits.
final _commitHash = RegExp(r'^[0-9a-f]{40}$');

Set<String> keysIn(String compiled) => {
  for (final match in _key.allMatches(compiled))
    if (!_commitHash.hasMatch(match[0]!)) match[0]!,
};
