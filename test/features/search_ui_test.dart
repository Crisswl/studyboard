import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/groups/data/study_group_repository_impl.dart';
import 'package:studyboard/features/notes/data/note_repository_impl.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

import '../helpers/test_harness.dart';

class _Seeded {
  const _Seeded({
    required this.oldPeriodId,
    required this.activePeriodId,
    required this.mathId,
    required this.programmingId,
    required this.taskId,
    required this.examId,
    required this.noteId,
    required this.groupId,
  });

  final String oldPeriodId;
  final String activePeriodId;
  final String mathId;
  final String programmingId;
  final String taskId;
  final String examId;
  final String noteId;
  final String groupId;
}

Future<_Seeded> _seed(WidgetTester tester, dynamic db) async {
  late final _Seeded seeded;
  await tester.runAsync(() async {
    final periods = PeriodRepositoryImpl(db.periodDao);
    final subjects = SubjectRepositoryImpl(db);
    final assessments = AssessmentRepositoryImpl(db);
    final notes = NoteRepositoryImpl(db);
    final groups = StudyGroupRepositoryImpl(db);

    final oldPeriod = await periods.createPeriod(
      name: '2025-2026',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2025, 9, 1),
      endDate: DateTime(2026, 6, 30),
      activate: true,
    );
    final activePeriod = await periods.createPeriod(
      name: '2026-2027',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2027, 6, 30),
      activate: true,
    );
    final math = await subjects.createSubject(
      periodId: activePeriod,
      name: 'Cálculo Diferencial',
      color: 0xFF5481E6,
      teacherName: 'Dra. Ruiz',
    );
    final programming = await subjects.createSubject(
      periodId: activePeriod,
      name: 'Programación',
      color: 0xFF4CC38A,
    );
    final task = await assessments.createAssessment(
      subjectId: math,
      kind: AssessmentKind.task,
      title: 'Parcial de cálculo',
      description: 'Integrales por partes',
      dueAt: DateTime(2026, 11, 10, 23, 59),
      isAllDay: false,
      priority: AssessmentPriority.high,
    );
    final exam = await assessments.createAssessment(
      subjectId: programming,
      kind: AssessmentKind.exam,
      title: 'Examen final',
      dueAt: DateTime(2026, 12, 15, 9),
      isAllDay: false,
      priority: AssessmentPriority.high,
    );
    final note = await notes.createNote(
      periodId: activePeriod,
      subjectId: math,
      title: 'Resumen de integrales',
      body: 'Regla de la cadena y ejemplos.',
    );
    final group = await groups.createGroup(
      periodId: activePeriod,
      subjectId: math,
      name: 'Equipo Cálculo',
      description: 'Estudiar los jueves',
      color: 0xFFD9689A,
    );
    await groups.addMember(
      groupId: group,
      name: 'Ana Torres',
      contact: 'ana@example.com',
    );

    seeded = _Seeded(
      oldPeriodId: oldPeriod,
      activePeriodId: activePeriod,
      mathId: math,
      programmingId: programming,
      taskId: task,
      examId: exam,
      noteId: note,
      groupId: group,
    );
  });
  return seeded;
}

Future<void> _useDesktop(WidgetTester tester) async {
  setTestWindow(tester, const Size(1440, 1000));
}

Future<void> _openSearchWithShortcut(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await tester.pumpAndSettle();
}

Future<void> _enterQuery(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const Key('search-field')), query);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets('global search opens with Ctrl/Cmd+K and matches every area', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    final seeded = await _seed(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await _openSearchWithShortcut(tester);
    expect(find.byKey(const Key('search-field')), findsOneWidget);
    expect(find.byKey(const Key('search-empty-hint')), findsOneWidget);
    expect(find.byKey(const Key('search-no-results')), findsNothing);

    // Accent-insensitive, case-insensitive query across all sections.
    await _enterQuery(tester, 'CALCULO');
    expect(find.byKey(const Key('search-section-periods')), findsNothing);
    expect(find.byKey(const Key('search-section-subjects')), findsOneWidget);
    expect(find.byKey(const Key('search-section-assessments')), findsOneWidget);
    expect(find.byKey(const Key('search-section-notes')), findsOneWidget);
    expect(find.byKey(const Key('search-section-groups')), findsOneWidget);
    expect(
      find.byKey(Key('search-result-subject-${seeded.mathId}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('search-result-subject-${seeded.programmingId}')),
      findsNothing,
    );
    expect(
      find.byKey(Key('search-result-assessment-${seeded.taskId}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('search-result-assessment-${seeded.examId}')),
      findsNothing,
    );
    expect(
      find.byKey(Key('search-result-note-${seeded.noteId}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('search-result-group-${seeded.groupId}')),
      findsOneWidget,
    );

    // Multi-token queries can combine fields, including group members.
    await _enterQuery(tester, 'ana correo');
    expect(find.byKey(const Key('search-no-results')), findsOneWidget);
    await _enterQuery(tester, 'ana example');
    expect(find.byKey(const Key('search-section-groups')), findsOneWidget);
    expect(find.byKey(const Key('search-section-subjects')), findsNothing);

    // Terms are searched by name, including inactive ones.
    await _enterQuery(tester, '2025');
    expect(
      find.byKey(Key('search-result-period-${seeded.oldPeriodId}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('search-result-period-${seeded.activePeriodId}')),
      findsNothing,
    );

    await _enterQuery(tester, 'no existe nada asi');
    expect(find.byKey(const Key('search-no-results')), findsOneWidget);
    expect(find.text('Sin resultados'), findsOneWidget);
  });

  testWidgets('search results navigate to their sections and can be cleared', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    final seeded = await _seed(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    // Open from the sidebar; the tooltip advertises the shortcut.
    await tester.tap(find.byTooltip('Buscar (Ctrl K)'));
    await tester.pumpAndSettle();
    await _enterQuery(tester, 'examen');
    await tester.tap(
      find.byKey(Key('search-result-assessment-${seeded.examId}')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(Key('assessment-toggle-${seeded.examId}')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('search-field')), findsNothing);

    Future<void> searchAndTap(String query, Key resultKey) async {
      await tester.tap(find.byTooltip('Buscar (Ctrl K)'));
      await tester.pumpAndSettle();
      await _enterQuery(tester, query);
      await tester.ensureVisible(find.byKey(resultKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(resultKey));
      await tester.pumpAndSettle();
    }

    await searchAndTap(
      'programacion',
      Key('search-result-subject-${seeded.programmingId}'),
    );
    expect(find.byKey(const Key('subject-new-button')), findsWidgets);
    expect(
      find.byKey(Key('subject-card-${seeded.programmingId}')),
      findsOneWidget,
    );

    await searchAndTap('resumen', Key('search-result-note-${seeded.noteId}'));
    expect(find.byKey(const Key('notes-new-button')), findsOneWidget);
    expect(find.byKey(Key('note-card-${seeded.noteId}')), findsOneWidget);

    await searchAndTap('equipo', Key('search-result-group-${seeded.groupId}'));
    expect(find.byKey(const Key('groups-new-button')), findsOneWidget);
    expect(find.byKey(Key('group-card-${seeded.groupId}')), findsOneWidget);

    // The clear button resets the query back to the initial hint.
    await tester.tap(find.byTooltip('Buscar (Ctrl K)'));
    await tester.pumpAndSettle();
    await _enterQuery(tester, 'calculo');
    expect(find.byKey(const Key('search-empty-hint')), findsNothing);
    await tester.tap(find.byTooltip('Limpiar búsqueda'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-empty-hint')), findsOneWidget);
    expect(find.text('calculo'), findsNothing);
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-field')), findsNothing);
  });
}
