import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> saveAttachmentFile({
  required Uint8List bytes,
  required String filename,
  String? mimeType,
}) async {
  final directory = await getApplicationDocumentsDirectory();
  final safeName = p
      .basename(filename)
      .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  var target = File(p.join(directory.path, safeName));
  if (await target.exists()) {
    final ext = p.extension(safeName);
    final base = p.basenameWithoutExtension(safeName);
    var index = 1;
    while (await target.exists()) {
      target = File(p.join(directory.path, '$base ($index)$ext'));
      index += 1;
    }
  }
  await target.writeAsBytes(bytes, flush: true);
  return target.path;
}
