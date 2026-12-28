import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/period_dao.dart';
import '../../../core/time/date_utils.dart';
import '../domain/academic_period.dart';
import '../domain/period_repository.dart';

/// Drift-backed implementation of [PeriodRepository].
class PeriodRepositoryImpl implements PeriodRepository {
  PeriodRepositoryImpl(this._dao, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final PeriodDao _dao;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<AcademicPeriod>> watchAll() {
    return _dao.watchAllPeriods().map(
      (rows) => rows.map(_mapRow).toList(growable: false),
    );
  }

  @override
  Stream<AcademicPeriod?> watchActive() {
    return _dao.watchActivePeriod().map(
      (row) => row == null ? null : _mapRow(row),
    );
  }

  @override
  Future<AcademicPeriod?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<List<AcademicPeriod>> getAll() async {
    final rows = await _dao.getAllPeriods();
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<String> createPeriod({
    required String name,
    required AcademicPeriodKind kind,
    required DateTime startDate,
    required DateTime endDate,
    required bool activate,
  }) async {
    final normalizedName = name.trim();
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    _validateName(normalizedName);
    _validateRange(start, end);

    if (await _dao.findByName(normalizedName) != null) {
      throw const PeriodValidationException(
        PeriodValidationError.duplicateName,
      );
    }

    final id = _uuid.v7();
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _dao.insertPeriod(
      AcademicPeriodsCompanion.insert(
        id: id,
        name: normalizedName,
        kind: Value(kind.dbValue),
        startDate: toIsoDate(start),
        endDate: toIsoDate(end),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
      activate: activate,
      now: nowMs,
    );
    return id;
  }

  @override
  Future<void> updatePeriod({
    required String id,
    required String name,
    required AcademicPeriodKind kind,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final normalizedName = name.trim();
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    _validateName(normalizedName);
    _validateRange(start, end);

    final duplicate = await _dao.findByName(normalizedName, excludingId: id);
    if (duplicate != null) {
      throw const PeriodValidationException(
        PeriodValidationError.duplicateName,
      );
    }

    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _dao.updatePeriod(
      id,
      AcademicPeriodsCompanion(
        name: Value(normalizedName),
        kind: Value(kind.dbValue),
        startDate: Value(toIsoDate(start)),
        endDate: Value(toIsoDate(end)),
        updatedAt: Value(nowMs),
      ),
    );
  }

  @override
  Future<void> setActive(String id) {
    return _dao.setActive(id, _now().toUtc().millisecondsSinceEpoch);
  }

  @override
  Future<void> deletePeriod(String id) {
    return _dao.softDelete(id, _now().toUtc().millisecondsSinceEpoch);
  }

  void _validateName(String name) {
    if (name.isEmpty) {
      throw const PeriodValidationException(PeriodValidationError.emptyName);
    }
    if (name.length > 80) {
      throw const PeriodValidationException(PeriodValidationError.nameTooLong);
    }
  }

  void _validateRange(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      throw const PeriodValidationException(
        PeriodValidationError.invalidDateRange,
      );
    }
  }

  AcademicPeriod _mapRow(AcademicPeriodRow row) {
    return AcademicPeriod(
      id: row.id,
      name: row.name,
      kind: AcademicPeriodKind.fromDb(row.kind),
      startDate: parseIsoDate(row.startDate),
      endDate: parseIsoDate(row.endDate),
      isActive: row.isActive,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }
}
