import 'package:drift/drift.dart';

import 'notes.dart';

/// A file attached to a note. The bytes are stored inline so the app stays
/// fully offline and self-contained on every platform.
@DataClassName('AttachmentRow')
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.restrict)();
  TextColumn get fileName => text().withLength(min: 1, max: 255)();
  TextColumn get mimeType => text().nullable()();
  IntColumn get sizeBytes => integer()();
  BlobColumn get data => blob()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
