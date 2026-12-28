import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../domain/class_block.dart';
import '../domain/schedule_repository.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  ScheduleRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<ClassBlock>> watchForPeriod(String periodId) {
    return _joinedQuery(periodId).watch().map(_mapRows);
  }

  @override
  Future<List<ClassBlock>> getForPeriod(String periodId) async {
    final rows = await _joinedQuery(periodId).get();
    return _mapRows(rows);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joinedQuery(String periodId) {
    return _db.select(_db.classBlocks).join([
        innerJoin(
          _db.subjects,
          _db.subjects.id.equalsExp(_db.classBlocks.subjectId),
        ),
      ])
      ..where(
        _db.subjects.periodId.equals(periodId) &
            _db.classBlocks.deletedAt.isNull() &
            _db.subjects.deletedAt.isNull(),
      )
      ..orderBy([
        OrderingTerm.asc(_db.classBlocks.weekday),
        OrderingTerm.asc(_db.classBlocks.startMinute),
      ]);
  }

  List<ClassBlock> _mapRows(List<TypedResult> rows) {
    return rows
        .map((row) => _map(row.readTable(_db.classBlocks)))
        .toList(growable: false);
  }

  @override
  Future<String> createBlock({
    required String subjectId,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String? room,
  }) async {
    final ids = await createBlocks(
      subjectId: subjectId,
      weekdays: [weekday],
      startMinute: startMinute,
      endMinute: endMinute,
      room: room,
    );
    return ids.single;
  }

  @override
  Future<List<String>> createBlocks({
    required String subjectId,
    required List<int> weekdays,
    required int startMinute,
    required int endMinute,
    String? room,
  }) async {
    final days = weekdays.toSet().toList()..sort();
    await _validate(
      subjectId: subjectId,
      weekdays: days,
      startMinute: startMinute,
      endMinute: endMinute,
    );
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final ids = <String>[];
    await _db.transaction(() async {
      for (final weekday in days) {
        final id = _uuid.v7();
        await _db
            .into(_db.classBlocks)
            .insert(
              ClassBlocksCompanion.insert(
                id: id,
                subjectId: subjectId,
                weekday: weekday,
                startMinute: startMinute,
                endMinute: endMinute,
                room: Value(_normalizeOptional(room)),
                createdAt: nowMs,
                updatedAt: nowMs,
              ),
            );
        ids.add(id);
      }
    });
    return ids;
  }

  @override
  Future<void> updateBlock({
    required String id,
    required String subjectId,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String? room,
  }) async {
    final existing = await (_db.select(
      _db.classBlocks,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (existing == null) throw const ClassBlockNotFoundException();
    await _validate(
      subjectId: subjectId,
      weekdays: [weekday],
      startMinute: startMinute,
      endMinute: endMinute,
      excludingId: id,
    );
    await (_db.update(_db.classBlocks)..where((t) => t.id.equals(id))).write(
      ClassBlocksCompanion(
        subjectId: Value(subjectId),
        weekday: Value(weekday),
        startMinute: Value(startMinute),
        endMinute: Value(endMinute),
        room: Value(_normalizeOptional(room)),
        updatedAt: Value(_now().toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  @override
  Future<void> deleteBlock(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final affected =
        await (_db.update(
          _db.classBlocks,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          ClassBlocksCompanion(
            deletedAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
    if (affected == 0) throw const ClassBlockNotFoundException();
  }

  Future<void> _validate({
    required String subjectId,
    required List<int> weekdays,
    required int startMinute,
    required int endMinute,
    String? excludingId,
  }) async {
    if (weekdays.isEmpty) {
      throw const ClassBlockValidationException(
        ClassBlockValidationError.invalidTime,
      );
    }
    for (final weekday in weekdays) {
      if (weekday < 1 || weekday > 7) {
        throw const ClassBlockValidationException(
          ClassBlockValidationError.invalidTime,
        );
      }
    }
    if (startMinute < 0 ||
        startMinute > 1439 ||
        endMinute < 1 ||
        endMinute > 1440 ||
        endMinute <= startMinute) {
      throw const ClassBlockValidationException(
        ClassBlockValidationError.invalidTime,
      );
    }
    final subject =
        await (_db.select(_db.subjects)
              ..where((t) => t.id.equals(subjectId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (subject == null) {
      throw const ClassBlockValidationException(
        ClassBlockValidationError.subjectMissing,
      );
    }
    final sameDayRows =
        await (_db.select(_db.classBlocks).join([
              innerJoin(
                _db.subjects,
                _db.subjects.id.equalsExp(_db.classBlocks.subjectId),
              ),
            ])..where(
              _db.classBlocks.weekday.isIn(weekdays) &
                  _db.classBlocks.deletedAt.isNull() &
                  _db.subjects.periodId.equals(subject.periodId) &
                  _db.subjects.deletedAt.isNull(),
            ))
            .get();
    final conflicts = <int>{};
    for (final row in sameDayRows) {
      final block = row.readTable(_db.classBlocks);
      if (excludingId != null && block.id == excludingId) continue;
      if (block.startMinute < endMinute && block.endMinute > startMinute) {
        conflicts.add(block.weekday);
      }
    }
    if (conflicts.isNotEmpty) {
      final sorted = conflicts.toList()..sort();
      throw ClassBlockValidationException(
        ClassBlockValidationError.overlap,
        conflictingWeekdays: sorted,
      );
    }
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  ClassBlock _map(ClassBlockRow row) {
    return ClassBlock(
      id: row.id,
      subjectId: row.subjectId,
      weekday: row.weekday,
      startMinute: row.startMinute,
      endMinute: row.endMinute,
      room: row.room,
    );
  }
}
