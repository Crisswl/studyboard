import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../domain/subject.dart';
import '../domain/subject_repository.dart';

class SubjectRepositoryImpl implements SubjectRepository {
  SubjectRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<Subject>> watchForPeriod(String periodId) {
    final query = _db.select(_db.subjects)
      ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch().map((rows) => rows.map(_map).toList(growable: false));
  }

  @override
  Future<List<Subject>> getForPeriod(String periodId) async {
    final query = _db.select(_db.subjects)
      ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    final rows = await query.get();
    return rows.map(_map).toList(growable: false);
  }

  @override
  Future<String> createSubject({
    required String periodId,
    required String name,
    required int color,
    String? teacherName,
  }) async {
    final normalized = name.trim();
    _validateName(normalized);
    if (await _findByName(periodId, normalized) != null) {
      throw const SubjectValidationException(
        SubjectValidationError.duplicateName,
      );
    }
    final id = _uuid.v7();
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db
        .into(_db.subjects)
        .insert(
          SubjectsCompanion.insert(
            id: id,
            periodId: periodId,
            name: normalized,
            color: color,
            teacherName: Value(_normalizeOptional(teacherName)),
            sortOrder: Value(nowMs),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    return id;
  }

  @override
  Future<void> updateSubject({
    required String id,
    required String name,
    required int color,
    String? teacherName,
  }) async {
    final normalized = name.trim();
    _validateName(normalized);
    final row = await _getRow(id);
    if (await _findByName(row.periodId, normalized, excludingId: id) != null) {
      throw const SubjectValidationException(
        SubjectValidationError.duplicateName,
      );
    }
    final affected =
        await (_db.update(
          _db.subjects,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          SubjectsCompanion(
            name: Value(normalized),
            color: Value(color),
            teacherName: Value(_normalizeOptional(teacherName)),
            updatedAt: Value(_now().toUtc().millisecondsSinceEpoch),
          ),
        );
    if (affected == 0) throw const SubjectNotFoundException();
  }

  @override
  Future<void> deleteSubject(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _getRow(id);
      if (await _hasLiveReferences(id)) {
        throw const SubjectInUseException();
      }
      await (_db.update(_db.subjects)..where((t) => t.id.equals(id))).write(
        SubjectsCompanion(deletedAt: Value(nowMs), updatedAt: Value(nowMs)),
      );
    });
  }

  Future<SubjectRow> _getRow(String id) async {
    final row = await (_db.select(
      _db.subjects,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (row == null) throw const SubjectNotFoundException();
    return row;
  }

  Future<SubjectRow?> _findByName(
    String periodId,
    String name, {
    String? excludingId,
  }) async {
    final rows = await (_db.select(
      _db.subjects,
    )..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())).get();
    final normalized = name.trim().toLowerCase();
    for (final row in rows) {
      if (excludingId != null && row.id == excludingId) continue;
      if (row.name.trim().toLowerCase() == normalized) return row;
    }
    return null;
  }

  Future<bool> _hasLiveReferences(String subjectId) async {
    final block =
        await (_db.select(_db.classBlocks)
              ..where(
                (t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (block != null) return true;

    final assessment =
        await (_db.select(_db.assessments)
              ..where(
                (t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (assessment != null) return true;

    final attendance =
        await (_db.select(_db.attendanceRecords)
              ..where(
                (t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (attendance != null) return true;

    final focus =
        await (_db.select(_db.focusSessions)
              ..where(
                (t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (focus != null) return true;

    final reminder =
        await (_db.select(_db.reminders)
              ..where(
                (t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    return reminder != null;
  }

  void _validateName(String name) {
    if (name.isEmpty) {
      throw const SubjectValidationException(SubjectValidationError.emptyName);
    }
    if (name.length > 120) {
      throw const SubjectValidationException(
        SubjectValidationError.nameTooLong,
      );
    }
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Subject _map(SubjectRow row) {
    return Subject(
      id: row.id,
      periodId: row.periodId,
      name: row.name,
      color: row.color,
      sortOrder: row.sortOrder,
      teacherName: row.teacherName,
    );
  }
}
