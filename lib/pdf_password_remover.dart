import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

Future<Uint8List> decryptPdf(File file, String password) async {
  if (password.contains(RegExp(r'[\r\n\x00]'))) {
    throw ArgumentError('Invalid password format');
  }
  if (!Platform.isLinux || !Platform.version.contains('linux_arm64')) {
    throw UnsupportedError('Bundled qpdf requires Linux ARM64');
  }
  final engine = await Isolate.resolvePackageUri(
    Uri.parse('package:pdf_password_remover/src/engine/qpdf'),
  );
  if (engine == null || engine.scheme != 'file') {
    throw StateError('Bundled qpdf asset is unavailable');
  }
  final process = await Process.start(engine.toFilePath(), [
    '--warning-exit-0', '--password-file=-', '--decrypt', file.absolute.path, '-',
  ]);
  final output = process.stdout.fold(BytesBuilder(copy: false), (bytes, chunk) {
    bytes.add(chunk);
    return bytes;
  });
  final stderr = process.stderr.drain<void>();
  try {
    process.stdin.writeln(password);
    await process.stdin.close();
    final bytes = await output;
    await stderr;
    if (await process.exitCode != 0) throw StateError('Unable to unlock PDF');
    return bytes.takeBytes();
  } finally {
    process.kill();
  }
}
