import 'package:drift/drift.dart';

import 'class_blocks.dart';
import 'subjects.dart';

/// A one-off change to the recurring schedule: a cancelled class, a rescheduled
/// class, or an extra session.
@DataClassName('ScheduleExceptionRow')
class ScheduleExceptions extends Table {
  TextColumn get id => text()();

  /// Null only for `extra` sessions.
  TextColumn get classBlockId => text().nullable().references(
    ClassBlocks,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get subjectId =>
      text().references(Subjects, #id, onDelete: KeyAction.restrict)();
  TextColumn get kind => text()();

  /// The occurrence date being changed. Required for `cancelled`/`rescheduled`.
  TextColumn get originalDate => text().nullable()();
  TextColumn get newDate => text().nullable()();
  IntColumn get newStartMinute => integer().nullable()();
  IntColumn get newEndMinute => integer().nullable()();
  TextColumn get newRoom => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('cancelled', 'rescheduled', 'extra'))",
  ];
}
