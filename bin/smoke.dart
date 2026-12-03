import 'dart:io';
import 'package:pdf_password_remover/pdf_password_remover.dart';

Future<void> main(List<String> args) async {
  stdout.add(await decryptPdf(File(args[0]), args[1]));
  await stdout.flush();
}
