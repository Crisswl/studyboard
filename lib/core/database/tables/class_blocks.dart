import 'package:drift/drift.dart';

import 'subjects.dart';

/// A weekly recurring class block.
///
/// Occurrences are not persisted: day, week, and month views expand blocks
/// within their effective date range (or the period bounds when null) and then
/// apply [ScheduleExceptions].
@DataClassName('ClassBlockRow')
class ClassBlocks extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId =>
      text().references(Subjects, #id, onDelete: KeyAction.restrict)();

  /// ISO-8601 weekday: 1 = Monday, 7 = Sunday.
  IntColumn get weekday => integer()();

  /// Minutes since midnight. [endMinute] is exclusive and may be 1440.
  IntColumn get startMinute => integer()();
  IntColumn get endMinute => integer()();
  TextColumn get room => text().nullable()();
  TextColumn get effectiveFrom => text().nullable()();
  TextColumn get effectiveUntil => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (weekday BETWEEN 1 AND 7)',
    'CHECK (start_minute BETWEEN 0 AND 1439)',
    'CHECK (end_minute BETWEEN 1 AND 1440)',
    'CHECK (end_minute > start_minute)',
  ];
}
