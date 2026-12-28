import 'dart:typed_data';

import 'note.dart';

enum NoteValidationError { emptyTitle, titleTooLong }

class NoteValidationException implements Exception {
  const NoteValidationException(this.error);

  final NoteValidationError error;

  @override
  String toString() => 'NoteValidationException($error)';
}

enum AttachmentValidationError { emptyFile, tooLarge, emptyName }

class AttachmentValidationException implements Exception {
  const AttachmentValidationException(this.error);

  final AttachmentValidationError error;

  @override
  String toString() => 'AttachmentValidationException($error)';
}

abstract interface class NoteRepository {
  /// Maximum attachment size accepted by [addAttachment] (10 MiB).
  static const int maxAttachmentBytes = 10 * 1024 * 1024;

  Stream<List<Note>> watchForPeriod(String periodId);

  Stream<List<Attachment>> watchAttachmentsForPeriod(String periodId);

  Future<String> createNote({
    required String periodId,
    String? subjectId,
    required String title,
    String? body,
  });

  Future<void> updateNote({
    required String id,
    String? subjectId,
    required String title,
    String? body,
  });

  /// Soft-deletes the note and its attachments.
  Future<void> deleteNote(String id);

  Future<String> addAttachment({
    required String noteId,
    required String fileName,
    String? mimeType,
    required Uint8List bytes,
  });

  Future<void> deleteAttachment(String id);
}
