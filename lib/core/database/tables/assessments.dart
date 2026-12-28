import 'package:drift/drift.dart';

import 'subjects.dart';

/// Tasks, exams, and other deadline-bearing work.
@DataClassName('AssessmentRow')
class Assessments extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId =>
      text().references(Subjects, #id, onDelete: KeyAction.restrict)();
  TextColumn get kind => text()();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  TextColumn get description => text().nullable()();

  /// UTC milliseconds since epoch. All-day items use UTC midnight of the
  /// calendar date and are rendered without timezone conversion.
  IntColumn get dueAt => integer()();
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// 0 = none, 1 = low, 2 = medium, 3 = high.
  IntColumn get priority => integer().withDefault(const Constant(0))();

  /// Optional grade for weighted averages. [score] is expressed over
  /// [maxScore] and [weight] is the relative weight of this item.
  RealColumn get score => real().nullable()();
  RealColumn get maxScore => real().withDefault(const Constant(100))();
  RealColumn get weight => real().withDefault(const Constant(1))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('task', 'exam', 'other'))",
    "CHECK (status IN ('pending', 'done', 'cancelled'))",
    'CHECK (priority BETWEEN 0 AND 3)',
  ];
}
