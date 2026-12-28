import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> saveIcsFile({
  required String content,
  required String filename,
}) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(content, flush: true);
  return file.path;
}
