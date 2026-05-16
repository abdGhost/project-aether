import 'dart:io';

Future<void> main() async {
  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    return;
  }

  final File reportFile = File('ARCHITECTURE_REPORT.md');
  final StringBuffer out = StringBuffer('# Aether Diagnostic Report\n');

  final String flutterCommand = Platform.isWindows ? 'flutter.bat' : 'flutter';
  final ProcessResult analyze = await Process.run(flutterCommand, <String>[
    'analyze',
  ]);
  out.writeln('### 1. Code Quality');
  out.writeln(
    analyze.exitCode == 0
        ? 'PASS: Zero static analysis warnings.'
        : 'FAIL: Static analysis found issues.',
  );

  final ProcessResult tests = await Process.run(flutterCommand, <String>[
    'test',
    'test/raid_concurrency_test.dart',
  ]);
  out.writeln('\n### 2. Concurrency Outcome');
  out.writeln(
    tests.exitCode == 0
        ? 'PASS: Your architecture survived the Thundering Herd.'
        : 'FAIL: The 50-request blast failed to yield exactly 15 slots.',
  );

  reportFile.writeAsStringSync(out.toString());
}
