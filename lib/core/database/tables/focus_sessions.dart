import 'package:drift/drift.dart';

import 'subjects.dart';

/// A completed focus-timer session, optionally linked to a subject.
@DataClassName('FocusSessionRow')
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId => text().nullable().references(
    Subjects,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer()();
  IntColumn get durationSeconds => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
