import 'package:drift/drift.dart';

import 'academic_periods.dart';

/// A recess or holiday range inside an academic period. Dates are stored as
/// ISO-8601 calendar dates (`YYYY-MM-DD`) and both ends are inclusive.
@DataClassName('PeriodBreakRow')
class PeriodBreaks extends Table {
  TextColumn get id => text()();
  TextColumn get periodId =>
      text().references(AcademicPeriods, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
