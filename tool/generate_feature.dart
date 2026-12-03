import 'dart:io';

Future<void> main() async {
  stdout.write('Feature name (snake_case): ');
  final feature = stdin.readLineSync()?.trim() ?? '';
  if (!RegExp(r'^[a-z][a-z0-9]*(?:_[a-z][a-z0-9]*)*$').hasMatch(feature)) {
    stderr.writeln('Enter a name such as stock_audit.');
    exitCode = 1;
    return;
  }

  final featurePath = 'lib/features/$feature';
  if (FileSystemEntity.typeSync(featurePath, followLinks: false) !=
      FileSystemEntityType.notFound) {
    stderr.writeln('Feature already exists at $featurePath.');
    exitCode = 1;
    return;
  }

  try {
    exitCode = await _runMason(['get']);
    if (exitCode != 0) return;

    exitCode = await _runMason([
      'make',
      'riverpod_feature',
      '--feature',
      feature,
      '--page',
      feature,
      '--controller',
      feature,
      '--on-conflict',
      'skip',
    ]);
    if (exitCode == 0) stdout.writeln('Feature created at $featurePath.');
  } on ProcessException catch (error) {
    stderr.writeln('Could not run Mason. Ensure it is installed and on PATH.');
    stderr.writeln(error.message);
    exitCode = 1;
  }
}

Future<int> _runMason(List<String> arguments) async {
  final process = await Process.start(
    'mason',
    arguments,
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  return process.exitCode;
}
