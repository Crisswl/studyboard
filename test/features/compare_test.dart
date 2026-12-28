import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/compare/data/period_comparison_service.dart';
import 'package:studyboard/features/compare/domain/period_comparison.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';
import 'package:studyboard/features/subjects/domain/subject.dart';

AcademicPeriod _period(
  String id,
  String name, {
  bool active = false,
  int year = 2026,
}) {
  return AcademicPeriod(
    id: id,
    name: name,
    kind: AcademicPeriodKind.schoolYear,
    startDate: DateTime(year, 1, 1),
    endDate: DateTime(year, 12, 31),
    isActive: active,
    createdAt: DateTime.utc(year, 1, 1),
    updatedAt: DateTime.utc(year, 1, 1),
  );
}

Subject _subject(String id, String periodId, String name, int color) {
  return Subject(
    id: id,
    periodId: periodId,
    name: name,
    color: color,
    sortOrder: 0,
  );
}

Assessment _grade(
  String id,
  String subjectId, {
  double? score,
  double maxScore = 100,
  double weight = 1,
}) {
  return Assessment(
    id: id,
    subjectId: subjectId,
    kind: AssessmentKind.exam,
    title: 'Item $id',
    dueAt: DateTime.utc(2026, 3, 1),
    isAllDay: true,
    status: AssessmentStatus.pending,
    priority: AssessmentPriority.none,
    score: score,
    maxScore: maxScore,
    weight: weight,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('summarizePeriod', () {
    test('computes weighted subject and overall averages', () {
      final summary = summarizePeriod(
        period: _period('p1', '2026', active: true),
        subjects: [
          _subject('math', 'p1', 'Matemáticas', 0xFF5481E6),
          _subject('physics', 'p1', 'Física', 0xFF4CC38A),
          _subject('chem', 'p1', 'Química', 0xFFE07A5F),
        ],
        assessments: [
          _grade('m1', 'math', score: 80, weight: 2),
          _grade('m2', 'math', score: 9, maxScore: 10, weight: 1),
          _grade('p1', 'physics'),
          _grade('c1', 'chem', score: 70),
        ],
      );

      expect(summary.gradedCount, 3);
      final math = summary.subjects.singleWhere((s) => s.subjectId == 'math');
      expect(math.average, closeTo(83.333, 0.001));
      expect(math.gradedCount, 2);
      final physics = summary.subjects.singleWhere(
        (s) => s.subjectId == 'physics',
      );
      expect(physics.average, isNull);
      expect(physics.gradedCount, 0);
      final chem = summary.subjects.singleWhere((s) => s.subjectId == 'chem');
      expect(chem.average, closeTo(70, 0.001));
      // Overall average is the mean of the graded subject averages.
      expect(summary.overallAverage, closeTo((83.333 + 70) / 2, 0.001));
    });

    test('returns null averages when no assessment has a grade', () {
      final summary = summarizePeriod(
        period: _period('p1', '2026'),
        subjects: [_subject('math', 'p1', 'Matemáticas', 0xFF5481E6)],
        assessments: [_grade('m1', 'math')],
      );
      expect(summary.hasGrades, isFalse);
      expect(summary.overallAverage, isNull);
      expect(summary.gradedCount, 0);
      expect(summary.subjects.single.average, isNull);
    });
  });

  group('buildSubjectComparison', () {
    test('matches subject names case-insensitively across periods', () {
      final first = PeriodGradeSummary(
        period: _period('p1', '2025', year: 2025),
        overallAverage: 72.5,
        gradedCount: 3,
        subjects: [
          SubjectGradeSummary(
            subjectId: 's1',
            name: 'Matemáticas',
            color: 0xFF5481E6,
            average: 75,
            gradedCount: 2,
          ),
          SubjectGradeSummary(
            subjectId: 's2',
            name: 'Biología',
            color: 0xFF4CC38A,
            average: 70,
            gradedCount: 1,
          ),
          SubjectGradeSummary(
            subjectId: 's3',
            name: 'Sin notas',
            color: 0xFFE07A5F,
            average: null,
            gradedCount: 0,
          ),
        ],
      );
      final second = PeriodGradeSummary(
        period: _period('p2', '2026', active: true),
        overallAverage: 90,
        gradedCount: 2,
        subjects: [
          SubjectGradeSummary(
            subjectId: 's4',
            name: '  matemáticas ',
            color: 0xFF8B6FE8,
            average: 90,
            gradedCount: 1,
          ),
          SubjectGradeSummary(
            subjectId: 's5',
            name: 'Arte',
            color: 0xFFD9689A,
            average: 90,
            gradedCount: 1,
          ),
          SubjectGradeSummary(
            subjectId: 's6',
            name: 'Biología',
            color: 0xFF4CC38A,
            average: null,
            gradedCount: 0,
          ),
        ],
      );

      final rows = buildSubjectComparison([first, second]);
      expect(rows.map((r) => r.displayName), [
        'Arte',
        'Biología',
        'Matemáticas',
      ]);
      final math = rows.singleWhere((r) => r.normalizedName == 'matemáticas');
      expect(math.averageByPeriodId, {'p1': 75.0, 'p2': 90.0});
      expect(math.color, 0xFF5481E6);
      final biology = rows.singleWhere((r) => r.normalizedName == 'biología');
      expect(biology.averageByPeriodId, {'p1': 70.0, 'p2': null});
      final art = rows.singleWhere((r) => r.normalizedName == 'arte');
      expect(art.averageByPeriodId, {'p2': 90.0});
      // Subjects without any grade are left out.
      expect(rows.any((r) => r.normalizedName == 'sin notas'), isFalse);
      expect(rows.any((r) => r.displayName == 'Sin notas'), isFalse);
    });
  });

  group('PeriodComparisonService', () {
    late AppDatabase db;
    late PeriodRepositoryImpl periods;
    late SubjectRepositoryImpl subjects;
    late AssessmentRepositoryImpl assessments;
    late PeriodComparisonService service;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      periods = PeriodRepositoryImpl(db.periodDao);
      subjects = SubjectRepositoryImpl(db);
      assessments = AssessmentRepositoryImpl(db);
      service = PeriodComparisonService(periods, subjects, assessments);
    });

    tearDown(() async {
      await db.close();
    });

    test('loads every period chronologically with weighted averages', () async {
      final p2025 = await periods.createPeriod(
        name: '2025',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2025, 1, 1),
        endDate: DateTime(2025, 12, 31),
        activate: true,
      );
      final p2026 = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: false,
      );
      await periods.setActive(p2026);

      final math2025 = await subjects.createSubject(
        periodId: p2025,
        name: 'Matemáticas',
        color: 0xFF5481E6,
      );
      await assessments.createAssessment(
        subjectId: math2025,
        kind: AssessmentKind.exam,
        title: 'Parcial 1',
        dueAt: DateTime(2025, 4, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 70,
      );
      await assessments.createAssessment(
        subjectId: math2025,
        kind: AssessmentKind.exam,
        title: 'Parcial 2',
        dueAt: DateTime(2025, 6, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 80,
      );
      await subjects.createSubject(
        periodId: p2025,
        name: 'Física',
        color: 0xFF4CC38A,
      );

      final math2026 = await subjects.createSubject(
        periodId: p2026,
        name: 'Matemáticas',
        color: 0xFF5481E6,
      );
      final art2026 = await subjects.createSubject(
        periodId: p2026,
        name: 'Arte',
        color: 0xFFD9689A,
      );
      await assessments.createAssessment(
        subjectId: math2026,
        kind: AssessmentKind.exam,
        title: 'Parcial 1',
        dueAt: DateTime(2026, 4, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 90,
      );
      await assessments.createAssessment(
        subjectId: art2026,
        kind: AssessmentKind.exam,
        title: 'Portafolio',
        dueAt: DateTime(2026, 5, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 100,
      );

      final summaries = await service.loadSummaries();
      expect(summaries.map((s) => s.period.id), [p2025, p2026]);
      expect(summaries.first.overallAverage, closeTo(75, 0.001));
      expect(summaries.first.gradedCount, 2);
      expect(summaries.last.overallAverage, closeTo(95, 0.001));
      expect(summaries.last.gradedCount, 2);
      expect(summaries.last.period.isActive, isTrue);

      final best = PeriodComparisonService.bestSummary(summaries);
      expect(best?.period.id, p2026);

      final rows = buildSubjectComparison(summaries);
      expect(rows.map((r) => r.displayName), ['Arte', 'Matemáticas']);
      final math = rows.singleWhere((r) => r.normalizedName == 'matemáticas');
      expect(math.averageByPeriodId[p2025], closeTo(75, 0.001));
      expect(math.averageByPeriodId[p2026], closeTo(90, 0.001));
    });

    test('returns an empty list when there are no periods', () async {
      expect(await service.loadSummaries(), isEmpty);
      expect(PeriodComparisonService.bestSummary(const []), isNull);
    });
  });
}
