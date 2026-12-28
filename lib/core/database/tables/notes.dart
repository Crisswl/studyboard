import 'package:drift/drift.dart';

import 'academic_periods.dart';
import 'subjects.dart';

/// A free-form study note inside an academic period, optionally tied to a
/// subject.
@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(AcademicPeriods, #id, onDelete: KeyAction.restrict)();
  TextColumn get subjectId => text().nullable().references(
    Subjects,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  TextColumn get body => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
