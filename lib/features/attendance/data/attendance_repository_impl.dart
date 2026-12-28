import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/date_utils.dart';
import '../domain/attendance_record.dart';
import '../domain/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<AttendanceRecord>> watchForPeriod(String periodId) {
    final query =
        _db.select(_db.attendanceRecords).join([
            innerJoin(
              _db.subjects,
              _db.subjects.id.equalsExp(_db.attendanceRecords.subjectId),
            ),
          ])
          ..where(
            _db.subjects.periodId.equals(periodId) &
                _db.attendanceRecords.deletedAt.isNull() &
                _db.subjects.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.desc(_db.attendanceRecords.date),
            OrderingTerm.asc(_db.attendanceRecords.subjectId),
          ]);
    return query.watch().map(
      (rows) => rows
          .map((row) => _map(row.readTable(_db.attendanceRecords)))
          .toList(growable: false),
    );
  }

  @override
  Future<void> mark({
    required String subjectId,
    required DateTime date,
    required AttendanceStatus status,
    String? note,
  }) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final isoDate = toIsoDate(dateOnly(date));
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.attendanceRecords)..where(
                (t) =>
                    t.subjectId.equals(subjectId) &
                    t.date.equals(isoDate) &
                    t.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      if (existing == null) {
        await _db
            .into(_db.attendanceRecords)
            .insert(
              AttendanceRecordsCompanion.insert(
                id: _uuid.v7(),
                subjectId: subjectId,
                date: isoDate,
                status: status.dbValue,
                note: Value(_normalizeOptional(note)),
                createdAt: nowMs,
                updatedAt: nowMs,
              ),
            );
      } else {
        await (_db.update(
          _db.attendanceRecords,
        )..where((t) => t.id.equals(existing.id))).write(
          AttendanceRecordsCompanion(
            status: Value(status.dbValue),
            note: Value(_normalizeOptional(note)),
            updatedAt: Value(nowMs),
          ),
        );
      }
    });
  }

  @override
  Future<void> clear({
    required String subjectId,
    required DateTime date,
  }) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final isoDate = toIsoDate(dateOnly(date));
    await (_db.update(_db.attendanceRecords)..where(
          (t) =>
              t.subjectId.equals(subjectId) &
              t.date.equals(isoDate) &
              t.deletedAt.isNull(),
        ))
        .write(
          AttendanceRecordsCompanion(
            deletedAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  AttendanceRecord _map(AttendanceRecordRow row) {
    return AttendanceRecord(
      id: row.id,
      subjectId: row.subjectId,
      date: parseIsoDate(row.date),
      status: AttendanceStatus.fromDb(row.status),
      note: row.note,
    );
  }
}
