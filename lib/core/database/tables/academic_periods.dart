import 'package:drift/drift.dart';

/// A school year, semester, trimester, quarter, or any other academic term.
///
/// Dates are stored as ISO-8601 calendar dates (`YYYY-MM-DD`). Timestamps are
/// UTC milliseconds since epoch, ready for a future sync layer.
@DataClassName('AcademicPeriodRow')
class AcademicPeriods extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get kind => text().withDefault(const Constant('semester'))();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (end_date >= start_date)',
    "CHECK (kind IN ('school_year', 'semester', 'trimester', 'quarter', 'other'))",
  ];
}
