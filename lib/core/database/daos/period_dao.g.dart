// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'period_dao.dart';

// ignore_for_file: type=lint
mixin _$PeriodDaoMixin on DatabaseAccessor<AppDatabase> {
  $AcademicPeriodsTable get academicPeriods => attachedDatabase.academicPeriods;
  $SubjectsTable get subjects => attachedDatabase.subjects;
  PeriodDaoManager get managers => PeriodDaoManager(this);
}

class PeriodDaoManager {
  final _$PeriodDaoMixin _db;
  PeriodDaoManager(this._db);
  $$AcademicPeriodsTableTableManager get academicPeriods =>
      $$AcademicPeriodsTableTableManager(
        _db.attachedDatabase,
        _db.academicPeriods,
      );
  $$SubjectsTableTableManager get subjects =>
      $$SubjectsTableTableManager(_db.attachedDatabase, _db.subjects);
}
