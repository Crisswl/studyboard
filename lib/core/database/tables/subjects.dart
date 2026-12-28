import 'package:drift/drift.dart';

import 'academic_periods.dart';

/// A course inside an academic term. Each subject owns its color and teacher.
@DataClassName('SubjectRow')
class Subjects extends Table {
  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(AcademicPeriods, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get teacherName => text().nullable()();

  /// Opaque ARGB color (`0xAARRGGBB`).
  IntColumn get color => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
