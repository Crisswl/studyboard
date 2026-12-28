import 'package:drift/drift.dart';

import 'assessments.dart';
import 'subjects.dart';

/// A reminder that is either standalone or linked to an assessment.
///
/// Linked reminders leave [subjectId] null and resolve the subject through the
/// assessment. If [offsetMinutes] is set, [remindAt] is materialized as
/// `dueAt + offsetMinutes` and recalculated whenever the due date changes.
@DataClassName('ReminderRow')
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get assessmentId => text().nullable().references(
    Assessments,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get subjectId => text().nullable().references(
    Subjects,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();

  /// UTC milliseconds since epoch.
  IntColumn get remindAt => integer()();
  IntColumn get offsetMinutes => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  IntColumn get dismissedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('scheduled', 'dismissed'))",
    'CHECK (assessment_id IS NOT NULL OR title IS NOT NULL)',
  ];
}
