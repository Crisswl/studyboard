import 'dart:typed_data';

/// A free-form study note inside an academic period.
class Note {
  const Note({
    required this.id,
    required this.periodId,
    required this.title,
    required this.body,
    this.subjectId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String periodId;
  final String? subjectId;
  final String title;
  final String? body;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// A file attached to a note, with its bytes stored inline.
class Attachment {
  const Attachment({
    required this.id,
    required this.noteId,
    required this.fileName,
    required this.sizeBytes,
    required this.data,
    this.mimeType,
    required this.createdAt,
  });

  final String id;
  final String noteId;
  final String fileName;
  final String? mimeType;
  final int sizeBytes;
  final Uint8List data;
  final DateTime createdAt;
}
