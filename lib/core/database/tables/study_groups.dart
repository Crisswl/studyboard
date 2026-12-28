import 'package:drift/drift.dart';

import 'academic_periods.dart';
import 'subjects.dart';

/// A local study group inside an academic period, optionally linked to one of
/// the user's subjects. Members are stored in [StudyGroupMembers].
@DataClassName('StudyGroupRow')
class StudyGroups extends Table {
  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(AcademicPeriods, #id, onDelete: KeyAction.restrict)();
  TextColumn get subjectId => text().nullable().references(
    Subjects,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get description => text().nullable()();
  TextColumn get meetingNote => text().nullable()();

  /// Opaque ARGB color (`0xAARRGGBB`).
  IntColumn get color => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
