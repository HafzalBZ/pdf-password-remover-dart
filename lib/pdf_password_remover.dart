import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> decryptPdf(File file, String password) async {
  if (password.contains(RegExp(r'[\r\n\x00]'))) {
    throw ArgumentError('Invalid password format');
  }
  final process = await Process.start('qpdf', [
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
