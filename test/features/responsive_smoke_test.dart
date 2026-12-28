import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/app/router.dart';
import 'package:studyboard/app/study_board_app.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/attendance/data/attendance_repository_impl.dart';
import 'package:studyboard/features/attendance/domain/attendance_record.dart';
import 'package:studyboard/features/breaks/data/break_repository_impl.dart';
import 'package:studyboard/features/focus/data/focus_repository_impl.dart';
import 'package:studyboard/features/groups/data/study_group_repository_impl.dart';
import 'package:studyboard/features/notes/data/note_repository_impl.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/schedule/data/schedule_repository_impl.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

import '../helpers/test_harness.dart';

const _routes = <String>[
  '/',
  '/agenda',
  '/schedule',
  '/subjects',
  '/grades',
  '/compare',
  '/attendance',
  '/focus',
  '/breaks',
  '/notes',
  '/groups',
  '/sync',
  '/scan',
  '/explore',
  '/settings',
  '/settings/periods',
  '/settings/import-schedule',
];

/// Seeds a realistic active term with long names and data in every module so
/// each page renders its populated state, not just its empty state.
Future<void> _seed(WidgetTester tester, dynamic db) async {
  await tester.runAsync(() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final periods = PeriodRepositoryImpl(db.periodDao);
    final subjects = SubjectRepositoryImpl(db);
    final assessments = AssessmentRepositoryImpl(db);
    final schedule = ScheduleRepositoryImpl(db);
    final attendance = AttendanceRepositoryImpl(db);
    final focus = FocusRepositoryImpl(db);
    final breaks = BreakRepositoryImpl(db);
    final notes = NoteRepositoryImpl(db);
    final groups = StudyGroupRepositoryImpl(db);

    final previous = await periods.createPeriod(
      name: '2025-2026',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(now.year - 1, 9, 1),
      endDate: DateTime(now.year, 7, 31),
      activate: true,
    );
    final active = await periods.createPeriod(
      name: '2026-2027 · Segundo Semestre',
      kind: AcademicPeriodKind.semester,
      startDate: today.subtract(const Duration(days: 60)),
      endDate: today.add(const Duration(days: 120)),
      activate: true,
    );

    final previousMath = await subjects.createSubject(
      periodId: previous,
      name: 'Matemáticas Aplicadas',
      color: 0xFF5481E6,
    );
    await assessments.createAssessment(
      subjectId: previousMath,
      kind: AssessmentKind.exam,
      title: 'Parcial final',
      dueAt: DateTime(now.year, 5, 20),
      isAllDay: true,
      priority: AssessmentPriority.none,
      score: 82,
    );

    final math = await subjects.createSubject(
      periodId: active,
      name: 'Cálculo Diferencial e Integral',
      color: 0xFF5481E6,
      teacherName: 'Dra. María Fernanda Ruiz',
    );
    final programming = await subjects.createSubject(
      periodId: active,
      name: 'Programación',
      color: 0xFF4CC38A,
      teacherName: 'Ing. Carlos Pérez',
    );

    await schedule.createBlocks(
      subjectId: math,
      weekdays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
      startMinute: 8 * 60,
      endMinute: 9 * 60 + 30,
      room: 'Aula B-204 · Edificio de Ingeniería',
    );
    await schedule.createBlocks(
      subjectId: programming,
      weekdays: [DateTime.tuesday, DateTime.thursday],
      startMinute: 10 * 60,
      endMinute: 12 * 60,
      room: 'Laboratorio 3',
    );

    await assessments.createAssessment(
      subjectId: math,
      kind: AssessmentKind.task,
      title: 'Serie de ejercicios sobre integrales por partes',
      description: 'Entregar en plataforma con procedimiento completo.',
      dueAt: now.add(const Duration(days: 2, hours: 3)),
      isAllDay: false,
      priority: AssessmentPriority.high,
      remindOffsetMinutes: -1440,
    );
    await assessments.createAssessment(
      subjectId: programming,
      kind: AssessmentKind.exam,
      title: 'Examen final',
      dueAt: now.add(const Duration(days: 12)),
      isAllDay: true,
      priority: AssessmentPriority.medium,
    );
    await assessments.createAssessment(
      subjectId: math,
      kind: AssessmentKind.task,
      title: 'Tarea vencida',
      dueAt: now.subtract(const Duration(days: 3)),
      isAllDay: true,
      priority: AssessmentPriority.high,
    );
    await assessments.createAssessment(
      subjectId: programming,
      kind: AssessmentKind.task,
      title: 'Práctica completada',
      dueAt: now.subtract(const Duration(days: 2)),
      isAllDay: true,
      priority: AssessmentPriority.low,
      score: 17,
      maxScore: 20,
      weight: 2,
    );

    await attendance.mark(
      subjectId: math,
      date: today,
      status: AttendanceStatus.present,
    );
    await attendance.mark(
      subjectId: programming,
      date: today.subtract(const Duration(days: 1)),
      status: AttendanceStatus.absent,
    );

    await focus.recordSession(
      startedAt: now.subtract(const Duration(minutes: 25)),
      endedAt: now,
      durationSeconds: 25 * 60,
      subjectId: math,
    );

    await breaks.createBreak(
      periodId: active,
      name: 'Receso de invierno',
      startDate: today.add(const Duration(days: 20)),
      endDate: today.add(const Duration(days: 30)),
      note: 'Sin clases.',
    );

    await notes.createNote(
      periodId: active,
      subjectId: math,
      title: 'Resumen de integrales',
      body: 'Integración por partes, sustitución trigonométrica y fracciones parciales.',
    );

    final group = await groups.createGroup(
      periodId: active,
      subjectId: math,
      name: 'Equipo de estudio de Cálculo',
      description: 'Repasar antes del examen final.',
      meetingNote: 'Jueves 18:00 · Biblioteca central',
      color: 0xFFD9689A,
    );
    await groups.addMember(
      groupId: group,
      name: 'Ana Torres',
      contact: 'ana.torres@example.com',
    );
    await groups.addMember(groupId: group, name: 'Luis Gómez');
  });
}

Future<void> _visitAllRoutes(WidgetTester tester, {required Size size}) async {
  setTestWindow(tester, size);
  final harness = await createTestHarness();
  registerTestHarnessCleanup(tester, harness.db);
  await _seed(tester, harness.db);

  await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(StudyBoardApp)),
  );
  final router = container.read(routerProvider);
  for (final route in _routes) {
    router.go(route);
    await tester.pumpAndSettle();
    final error = tester.takeException();
    expect(error, isNull, reason: 'Route $route threw at ${size.width}px');
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets('every route renders without overflow on a phone-sized window', (
    tester,
  ) async {
    await _visitAllRoutes(tester, size: const Size(390, 844));
  });

  testWidgets('every route renders without overflow on a desktop window', (
    tester,
  ) async {
    await _visitAllRoutes(tester, size: const Size(1440, 1000));
  });

  testWidgets('every route renders with large text on a small phone', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _visitAllRoutes(tester, size: const Size(360, 780));
  });
}
