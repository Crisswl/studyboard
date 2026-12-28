import 'package:drift/drift.dart';

import 'subjects.dart';

/// One attendance mark for a subject on a calendar date.
///
/// Dates are stored as ISO-8601 calendar dates (`YYYY-MM-DD`), like academic
/// periods, so they never shift with time zones.
@DataClassName('AttendanceRecordRow')
class AttendanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId =>
      text().references(Subjects, #id, onDelete: KeyAction.restrict)();
  TextColumn get date => text()();
  TextColumn get status => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('present', 'absent', 'late', 'excused'))",
  ];
}
