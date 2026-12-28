import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../../../core/time/date_utils.dart';
import '../domain/break_repository.dart';
import '../domain/period_break.dart';

class BreakRepositoryImpl implements BreakRepository {
  BreakRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<PeriodBreak>> watchForPeriod(String periodId) {
    final query = _db.select(_db.periodBreaks)
      ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.startDate),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch().map((rows) => rows.map(_map).toList(growable: false));
  }

  @override
  Future<String> createBreak({
    required String periodId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    String? note,
  }) async {
    final normalized = _validate(name, startDate, endDate);
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final id = _uuid.v7();
    await _db
        .into(_db.periodBreaks)
        .insert(
          PeriodBreaksCompanion.insert(
            id: id,
            periodId: periodId,
            name: normalized,
            startDate: toIsoDate(dateOnly(startDate)),
            endDate: toIsoDate(dateOnly(endDate)),
            note: Value(_normalizeOptional(note)),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    return id;
  }

  @override
  Future<void> updateBreak({
    required String id,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    String? note,
  }) async {
    final normalized = _validate(name, startDate, endDate);
    final affected =
        await (_db.update(
          _db.periodBreaks,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          PeriodBreaksCompanion(
            name: Value(normalized),
            startDate: Value(toIsoDate(dateOnly(startDate))),
            endDate: Value(toIsoDate(dateOnly(endDate))),
            note: Value(_normalizeOptional(note)),
            updatedAt: Value(_now().toUtc().millisecondsSinceEpoch),
          ),
        );
    if (affected == 0) throw const BreakNotFoundException();
  }

  @override
  Future<void> deleteBreak(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final affected =
        await (_db.update(
          _db.periodBreaks,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          PeriodBreaksCompanion(
            deletedAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
    if (affected == 0) throw const BreakNotFoundException();
  }

  String _validate(String name, DateTime startDate, DateTime endDate) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw const BreakValidationException(BreakValidationError.emptyName);
    }
    if (normalized.length > 120) {
      throw const BreakValidationException(BreakValidationError.nameTooLong);
    }
    if (dateOnly(endDate).isBefore(dateOnly(startDate))) {
      throw const BreakValidationException(BreakValidationError.invalidRange);
    }
    return normalized;
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  PeriodBreak _map(PeriodBreakRow row) {
    return PeriodBreak(
      id: row.id,
      periodId: row.periodId,
      name: row.name,
      startDate: parseIsoDate(row.startDate),
      endDate: parseIsoDate(row.endDate),
      note: row.note,
    );
  }
}
