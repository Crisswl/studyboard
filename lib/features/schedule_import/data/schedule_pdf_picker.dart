import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

/// A timetable PDF chosen by the user.
class PickedSchedulePdf {
  const PickedSchedulePdf({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

typedef SchedulePdfPicker = Future<PickedSchedulePdf?> Function();

Future<PickedSchedulePdf?> pickSchedulePdf() async {
  const typeGroup = XTypeGroup(
    label: 'PDF',
    extensions: ['pdf'],
    mimeTypes: ['application/pdf'],
    uniformTypeIdentifiers: ['com.adobe.pdf'],
  );
  final file = await openFile(acceptedTypeGroups: [typeGroup]);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedSchedulePdf(fileName: file.name, bytes: bytes);
}
