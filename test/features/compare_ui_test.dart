import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

import '../helpers/test_harness.dart';

Future<void> _useDesktop(WidgetTester tester) async {
  setTestWindow(tester, const Size(1440, 1000));
}

Future<void> _openExploreModule(WidgetTester tester, String moduleId) async {
  await tester.tap(find.byKey(const Key('nav-/explore')));
  await tester.pumpAndSettle();
  final module = find.byKey(Key('explore-$moduleId'));
  await tester.ensureVisible(module);
  await tester.pumpAndSettle();
  await tester.tap(module);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets('compares overall and per-subject averages across periods', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    late final String p2025;
    late final String p2026;
    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      final subjects = SubjectRepositoryImpl(harness.db);
      final assessments = AssessmentRepositoryImpl(harness.db);
      p2025 = await periods.createPeriod(
        name: '2025',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2025, 1, 1),
        endDate: DateTime(2025, 12, 31),
        activate: true,
      );
      p2026 = await periods.createPeriod(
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
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'compare-periods');
    expect(find.text('Comparar periodos'), findsWidgets);
    expect(find.byKey(const Key('compare-one-period-hint')), findsNothing);

    final avg2025 = tester.widget<Text>(
      find.byKey(Key('compare-average-$p2025')),
    );
    final avg2026 = tester.widget<Text>(
      find.byKey(Key('compare-average-$p2026')),
    );
    expect(avg2025.data, '75.0');
    expect(avg2026.data, '95.0');
    expect(find.byKey(Key('compare-best-$p2026')), findsOneWidget);
    expect(find.byKey(Key('compare-best-$p2025')), findsNothing);
    expect(find.byKey(Key('compare-active-$p2026')), findsOneWidget);
    expect(find.byKey(Key('compare-active-$p2025')), findsNothing);

    final mathRow = find.byKey(const Key('compare-subject-matemáticas'));
    expect(mathRow, findsOneWidget);
    expect(
      find.descendant(of: mathRow, matching: find.text('Matemáticas')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mathRow, matching: find.text('75.0')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mathRow, matching: find.text('90.0')),
      findsOneWidget,
    );
    final artRow = find.byKey(const Key('compare-subject-arte'));
    expect(artRow, findsOneWidget);
    expect(
      find.descendant(of: artRow, matching: find.text('—')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: artRow, matching: find.text('100.0')),
      findsOneWidget,
    );
    // Física has no grades in any period, so it is not listed.
    expect(find.byKey(const Key('compare-subject-física')), findsNothing);

    await tester.tap(find.byKey(const Key('compare-refresh-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('compare-average-$p2026')), findsOneWidget);

    // The Grades screen links to the comparison as well.
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await _openExploreModule(tester, 'grades');
    await tester.tap(find.byKey(const Key('grades-compare-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('compare-refresh-button')), findsOneWidget);
  });

  testWidgets('shows an honest empty state when no period has grades', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: true,
      );
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await _openExploreModule(tester, 'compare-periods');
    expect(find.text('Aún no hay notas para comparar'), findsOneWidget);

    await tester.tap(find.text('Ir a Calificaciones'));
    await tester.pumpAndSettle();
    expect(find.text('Calificaciones'), findsWidgets);
  });

  testWidgets('shows a hint when only one period has grades', (tester) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    late final String periodId;
    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      periodId = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: true,
      );
      final subjects = SubjectRepositoryImpl(harness.db);
      final assessments = AssessmentRepositoryImpl(harness.db);
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Historia',
        color: 0xFF5481E6,
      );
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.exam,
        title: 'Parcial',
        dueAt: DateTime(2026, 4, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 85,
      );
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await _openExploreModule(tester, 'compare-periods');
    expect(find.byKey(const Key('compare-one-period-hint')), findsOneWidget);
    expect(find.byKey(Key('compare-best-$periodId')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(Key('compare-average-$periodId'))).data,
      '85.0',
    );
  });
}
