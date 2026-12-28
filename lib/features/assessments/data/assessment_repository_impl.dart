import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_exceptions.dart';
import '../domain/assessment.dart';
import '../domain/assessment_repository.dart';

class AssessmentRepositoryImpl implements AssessmentRepository {
  AssessmentRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  JoinedSelectStatement<HasResultSet, dynamic> _joinedQuery(String periodId) {
    return _db.select(_db.assessments).join([
        innerJoin(
          _db.subjects,
          _db.subjects.id.equalsExp(_db.assessments.subjectId),
        ),
      ])
      ..where(
        _db.subjects.periodId.equals(periodId) &
            _db.assessments.deletedAt.isNull() &
            _db.subjects.deletedAt.isNull(),
      )
      ..orderBy([OrderingTerm.asc(_db.assessments.dueAt)]);
  }

  List<Assessment> _mapRows(List<TypedResult> rows) {
    return rows
        .map((row) => _map(row.readTable(_db.assessments)))
        .toList(growable: false);
  }

  @override
  Stream<List<Assessment>> watchForPeriod(String periodId) {
    return _joinedQuery(periodId).watch().map(_mapRows);
  }

  @override
  Future<List<Assessment>> getForPeriod(String periodId) async {
    final rows = await _joinedQuery(periodId).get();
    return _mapRows(rows);
  }

  @override
  Stream<List<AssessmentReminder>> watchRemindersForPeriod(String periodId) {
    final query =
        _db.select(_db.reminders).join([
            innerJoin(
              _db.assessments,
              _db.assessments.id.equalsExp(_db.reminders.assessmentId),
            ),
            innerJoin(
              _db.subjects,
              _db.subjects.id.equalsExp(_db.assessments.subjectId),
            ),
          ])
          ..where(
            _db.subjects.periodId.equals(periodId) &
                _db.reminders.deletedAt.isNull() &
                _db.reminders.status.equals('scheduled') &
                _db.assessments.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.asc(_db.reminders.remindAt)]);
    return query.watch().map(
      (rows) => rows
          .map((row) => _mapReminder(row.readTable(_db.reminders)))
          .toList(growable: false),
    );
  }

  @override
  Future<String> createAssessment({
    required String subjectId,
    required AssessmentKind kind,
    required String title,
    required DateTime dueAt,
    required bool isAllDay,
    required AssessmentPriority priority,
    String? description,
    double? score,
    double maxScore = 100,
    double weight = 1,
    int? remindOffsetMinutes,
  }) async {
    final normalized = title.trim();
    _validate(
      title: normalized,
      score: score,
      maxScore: maxScore,
      weight: weight,
    );
    await _requireSubject(subjectId);
    final id = _uuid.v7();
    final now = _now();
    final nowMs = now.toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.assessments)
          .insert(
            AssessmentsCompanion.insert(
              id: id,
              subjectId: subjectId,
              kind: kind.dbValue,
              title: normalized,
              description: Value(_normalizeOptional(description)),
              dueAt: dueAt.toUtc().millisecondsSinceEpoch,
              isAllDay: Value(isAllDay),
              priority: Value(priority.dbValue),
              score: Value(score),
              maxScore: Value(maxScore),
              weight: Value(weight),
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
      await _replaceReminder(
        assessmentId: id,
        title: normalized,
        dueAt: dueAt,
        isAllDay: isAllDay,
        offsetMinutes: remindOffsetMinutes,
        nowMs: nowMs,
      );
    });
    return id;
  }

  @override
  Future<void> updateAssessment({
    required String id,
    required String subjectId,
    required AssessmentKind kind,
    required String title,
    required DateTime dueAt,
    required bool isAllDay,
    required AssessmentPriority priority,
    String? description,
    double? score,
    double maxScore = 100,
    double weight = 1,
    int? remindOffsetMinutes,
  }) async {
    final normalized = title.trim();
    _validate(
      title: normalized,
      score: score,
      maxScore: maxScore,
      weight: weight,
    );
    await _requireSubject(subjectId);
    final now = _now();
    final nowMs = now.toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final affected =
          await (_db.update(
            _db.assessments,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            AssessmentsCompanion(
              subjectId: Value(subjectId),
              kind: Value(kind.dbValue),
              title: Value(normalized),
              description: Value(_normalizeOptional(description)),
              dueAt: Value(dueAt.toUtc().millisecondsSinceEpoch),
              isAllDay: Value(isAllDay),
              priority: Value(priority.dbValue),
              score: Value(score),
              maxScore: Value(maxScore),
              weight: Value(weight),
              updatedAt: Value(nowMs),
            ),
          );
      if (affected == 0) throw const AssessmentNotFoundException();
      await _replaceReminder(
        assessmentId: id,
        title: normalized,
        dueAt: dueAt,
        isAllDay: isAllDay,
        offsetMinutes: remindOffsetMinutes,
        nowMs: nowMs,
      );
    });
  }

  @override
  Future<void> setStatus(String id, AssessmentStatus status) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final affected =
        await (_db.update(
          _db.assessments,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          AssessmentsCompanion(
            status: Value(status.dbValue),
            completedAt: Value(status == AssessmentStatus.done ? nowMs : null),
            updatedAt: Value(nowMs),
          ),
        );
    if (affected == 0) throw const AssessmentNotFoundException();
  }

  @override
  Future<void> deleteAssessment(String id) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final affected =
          await (_db.update(
            _db.assessments,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            AssessmentsCompanion(
              deletedAt: Value(nowMs),
              updatedAt: Value(nowMs),
            ),
          );
      if (affected == 0) throw const AssessmentNotFoundException();
      await (_db.update(
        _db.reminders,
      )..where((t) => t.assessmentId.equals(id) & t.deletedAt.isNull())).write(
        RemindersCompanion(deletedAt: Value(nowMs), updatedAt: Value(nowMs)),
      );
    });
  }

  Future<void> _replaceReminder({
    required String assessmentId,
    required String title,
    required DateTime dueAt,
    required bool isAllDay,
    required int? offsetMinutes,
    required int nowMs,
  }) async {
    await (_db.update(_db.reminders)..where(
          (t) => t.assessmentId.equals(assessmentId) & t.deletedAt.isNull(),
        ))
        .write(
          RemindersCompanion(deletedAt: Value(nowMs), updatedAt: Value(nowMs)),
        );
    if (offsetMinutes == null) return;
    // All-day deadlines store their date in UTC fields; anchor their reminder
    // at 09:00 local time so offsets land on sensible hours for every zone.
    final base = isAllDay
        ? DateTime(dueAt.year, dueAt.month, dueAt.day, 9).toUtc()
        : dueAt.toUtc();
    final remindAt = base
        .add(Duration(minutes: offsetMinutes))
        .millisecondsSinceEpoch;
    await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: _uuid.v7(),
            assessmentId: Value(assessmentId),
            title: Value(title),
            remindAt: remindAt,
            offsetMinutes: Value(offsetMinutes),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
  }

  Future<void> _requireSubject(String subjectId) async {
    final subject =
        await (_db.select(_db.subjects)
              ..where((t) => t.id.equals(subjectId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (subject == null) {
      throw const AssessmentValidationException(
        AssessmentValidationError.subjectMissing,
      );
    }
  }

  void _validate({
    required String title,
    required double? score,
    required double maxScore,
    required double weight,
  }) {
    if (title.isEmpty) {
      throw const AssessmentValidationException(
        AssessmentValidationError.emptyTitle,
      );
    }
    if (title.length > 160) {
      throw const AssessmentValidationException(
        AssessmentValidationError.titleTooLong,
      );
    }
    if (score != null) {
      if (score < 0 || maxScore <= 0 || weight <= 0) {
        throw const AssessmentValidationException(
          AssessmentValidationError.invalidGrade,
        );
      }
    } else if (maxScore <= 0 || weight <= 0) {
      throw const AssessmentValidationException(
        AssessmentValidationError.invalidGrade,
      );
    }
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Assessment _map(AssessmentRow row) {
    return Assessment(
      id: row.id,
      subjectId: row.subjectId,
      kind: AssessmentKind.fromDb(row.kind),
      title: row.title,
      description: row.description,
      dueAt: DateTime.fromMillisecondsSinceEpoch(row.dueAt, isUtc: true),
      isAllDay: row.isAllDay,
      status: AssessmentStatus.fromDb(row.status),
      priority: AssessmentPriority.fromDb(row.priority),
      score: row.score,
      maxScore: row.maxScore,
      weight: row.weight,
      completedAt: row.completedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.completedAt!, isUtc: true),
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

  AssessmentReminder _mapReminder(ReminderRow row) {
    return AssessmentReminder(
      id: row.id,
      assessmentId: row.assessmentId!,
      title: row.title ?? '',
      remindAt: DateTime.fromMillisecondsSinceEpoch(
        row.remindAt,
        isUtc: true,
      ).toLocal(),
      offsetMinutes: row.offsetMinutes,
      status: row.status,
    );
  }
}
