import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<Note>> watchForPeriod(String periodId) {
    final query = _db.select(_db.notes)
      ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.updatedAt),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch().map(
      (rows) => rows.map(_mapNote).toList(growable: false),
    );
  }

  @override
  Stream<List<Attachment>> watchAttachmentsForPeriod(String periodId) {
    final query =
        _db.select(_db.attachments).join([
            innerJoin(
              _db.notes,
              _db.notes.id.equalsExp(_db.attachments.noteId),
            ),
          ])
          ..where(
            _db.notes.periodId.equals(periodId) &
                _db.notes.deletedAt.isNull() &
                _db.attachments.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.asc(_db.attachments.createdAt),
            OrderingTerm.asc(_db.attachments.fileName),
          ]);
    return query.watch().map(
      (rows) => rows
          .map((row) => _mapAttachment(row.readTable(_db.attachments)))
          .toList(growable: false),
    );
  }

  @override
  Future<String> createNote({
    required String periodId,
    String? subjectId,
    required String title,
    String? body,
  }) async {
    final normalized = _validateTitle(title);
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final id = _uuid.v7();
    await _db
        .into(_db.notes)
        .insert(
          NotesCompanion.insert(
            id: id,
            periodId: periodId,
            subjectId: Value(_normalizeOptional(subjectId)),
            title: normalized,
            body: Value(_normalizeOptional(body)),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    return id;
  }

  @override
  Future<void> updateNote({
    required String id,
    String? subjectId,
    required String title,
    String? body,
  }) async {
    final normalized = _validateTitle(title);
    final affected =
        await (_db.update(
          _db.notes,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          NotesCompanion(
            subjectId: Value(_normalizeOptional(subjectId)),
            title: Value(normalized),
            body: Value(_normalizeOptional(body)),
            updatedAt: Value(_now().toUtc().millisecondsSinceEpoch),
          ),
        );
    if (affected == 0) throw const NoteNotFoundException();
  }

  @override
  Future<void> deleteNote(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final affected =
          await (_db.update(
            _db.notes,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            NotesCompanion(deletedAt: Value(nowMs), updatedAt: Value(nowMs)),
          );
      if (affected == 0) throw const NoteNotFoundException();
      await (_db.update(
        _db.attachments,
      )..where((t) => t.noteId.equals(id) & t.deletedAt.isNull())).write(
        AttachmentsCompanion(deletedAt: Value(nowMs), updatedAt: Value(nowMs)),
      );
    });
  }

  @override
  Future<String> addAttachment({
    required String noteId,
    required String fileName,
    String? mimeType,
    required Uint8List bytes,
  }) async {
    final normalized = fileName.trim();
    if (normalized.isEmpty) {
      throw const AttachmentValidationException(
        AttachmentValidationError.emptyName,
      );
    }
    if (bytes.isEmpty) {
      throw const AttachmentValidationException(
        AttachmentValidationError.emptyFile,
      );
    }
    if (bytes.length > NoteRepository.maxAttachmentBytes) {
      throw const AttachmentValidationException(
        AttachmentValidationError.tooLarge,
      );
    }
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final id = _uuid.v7();
    await _db.transaction(() async {
      final note =
          await (_db.select(_db.notes)
                ..where((t) => t.id.equals(noteId) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (note == null) throw const NoteNotFoundException();
      await _db
          .into(_db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: id,
              noteId: noteId,
              fileName: normalized.length > 255
                  ? normalized.substring(normalized.length - 255)
                  : normalized,
              mimeType: Value(_normalizeOptional(mimeType)),
              sizeBytes: bytes.length,
              data: bytes,
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
      await (_db.update(_db.notes)..where((t) => t.id.equals(noteId))).write(
        NotesCompanion(updatedAt: Value(nowMs)),
      );
    });
    return id;
  }

  @override
  Future<void> deleteAttachment(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final affected =
        await (_db.update(
          _db.attachments,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          AttachmentsCompanion(
            deletedAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
    if (affected == 0) throw const AttachmentNotFoundException();
  }

  String _validateTitle(String title) {
    final normalized = title.trim();
    if (normalized.isEmpty) {
      throw const NoteValidationException(NoteValidationError.emptyTitle);
    }
    if (normalized.length > 160) {
      throw const NoteValidationException(NoteValidationError.titleTooLong);
    }
    return normalized;
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Note _mapNote(NoteRow row) {
    return Note(
      id: row.id,
      periodId: row.periodId,
      subjectId: row.subjectId,
      title: row.title,
      body: row.body,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ).toLocal(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ).toLocal(),
    );
  }

  Attachment _mapAttachment(AttachmentRow row) {
    return Attachment(
      id: row.id,
      noteId: row.noteId,
      fileName: row.fileName,
      mimeType: row.mimeType,
      sizeBytes: row.sizeBytes,
      data: row.data,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ).toLocal(),
    );
  }
}
