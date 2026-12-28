import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

/// A file chosen by the user, ready to be stored as an attachment.
class PickedAttachment {
  const PickedAttachment({
    required this.fileName,
    required this.bytes,
    this.mimeType,
  });

  final String fileName;
  final String? mimeType;
  final Uint8List bytes;
}

/// Opens the platform file picker and reads the selected file. Returns `null`
/// when the user cancels.
Future<PickedAttachment?> pickAttachmentFile() async {
  final file = await openFile();
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedAttachment(
    fileName: file.name,
    mimeType: file.mimeType,
    bytes: bytes,
  );
}
