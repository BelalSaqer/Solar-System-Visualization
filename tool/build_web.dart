import 'dart:io';

/// The release web build:
///
///     dart run tool/build_web.dart
///
/// Anyone can read a web build, so this fails if the result contains something
/// that looks like an API key. Version 1 shipped its NASA key that way.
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

  final keys = keysIn(File('build/web/main.dart.js').readAsStringSync());
  if (keys.isEmpty) {
    stdout.writeln('No API keys in main.dart.js.');
    return;
  }
  // Not printed in full: CI logs can be public too.
  stderr.writeln(
    'main.dart.js contains what looks like an API key: ${[for (final k in keys) '${k.substring(0, 4)}…']}',
  );
  exitCode = 1;
}

/// A string of exactly 40 letters and digits, with at least one digit, is what
/// NASA's keys look like. Google's start with AIza.
final _key = RegExp(r'''(?<=["'])(?:(?=[A-Za-z]*\d)[A-Za-z0-9]{40}|AIza[A-Za-z0-9_-]{35})(?=["'])''');

Set<String> keysIn(String compiled) => {for (final match in _key.allMatches(compiled)) match[0]!};
