import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/breaks/data/break_repository_impl.dart';
import 'package:studyboard/features/export/presentation/export_actions.dart';
import 'package:studyboard/features/notes/data/attachment_picker.dart';
import 'package:studyboard/features/notes/presentation/providers/note_providers.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/schedule/data/schedule_repository_impl.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

import '../helpers/test_harness.dart';

Future<void> _useDesktop(WidgetTester tester) async {
  setTestWindow(tester, const Size(1440, 1000));
}

Future<void> _flushSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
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

  testWidgets('creates and deletes a recess, and home shows the break banner', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    late final String periodId;
    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      final now = DateTime.now();
      periodId = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(now.year, 1, 1),
        endDate: DateTime(now.year, 12, 31),
        activate: true,
      );
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    expect(find.text('Hoy no hay clases'), findsOneWidget);

    await _openExploreModule(tester, 'breaks');
    expect(find.text('Recesos'), findsWidgets);
    expect(find.text('Sin recesos'), findsOneWidget);

    await tester.tap(find.byKey(const Key('breaks-new-button')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo receso'), findsWidgets);

    await tester.tap(find.byKey(const Key('break-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre para el receso.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('break-name-field')),
      'Semana Santa',
    );
    await tester.tap(find.byKey(const Key('break-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Receso guardado.'), findsOneWidget);
    expect(find.text('Semana Santa'), findsOneWidget);

    final rows = await tester.runAsync(
      () => harness.db.select(harness.db.periodBreaks).get(),
    );
    final breakId = rows!.single.id;
    expect(rows.single.periodId, periodId);
    await _flushSnackBar(tester);

    // A break covering today replaces today's classes on the home hero.
    await tester.runAsync(() async {
      final breaks = BreakRepositoryImpl(harness.db);
      final today = DateTime.now();
      await breaks.createBreak(
        periodId: periodId,
        name: 'Receso de hoy',
        startDate: DateTime(today.year, today.month, today.day),
        endDate: DateTime(today.year, today.month, today.day),
      );
    });
    await tester.tap(find.byKey(const Key('nav-/')));
    await tester.pumpAndSettle();
    expect(find.text('Hoy estás de receso: Receso de hoy'), findsOneWidget);

    await _openExploreModule(tester, 'breaks');
    await tester.tap(find.byKey(Key('break-delete-$breakId')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar «Semana Santa»?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('break-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Receso eliminado.'), findsOneWidget);
    expect(find.text('Semana Santa'), findsNothing);
  });

  testWidgets('creates a note, attaches, downloads, and removes a file', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    late final String subjectId;
    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      final periodId = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: true,
      );
      final subjects = SubjectRepositoryImpl(harness.db);
      subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Biología',
        color: 0xFF4CC38A,
      );
    });

    await tester.pumpWidget(
      buildTestApp(
        db: harness.db,
        prefs: harness.prefs,
        overrides: [
          attachmentPickerProvider.overrideWithValue(
            () async => PickedAttachment(
              fileName: 'resumen.txt',
              mimeType: 'text/plain',
              bytes: Uint8List.fromList([104, 105]),
            ),
          ),
          attachmentSaverProvider.overrideWithValue(
            ({
              required Uint8List bytes,
              required String filename,
              String? mimeType,
            }) async => '/tmp/$filename',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'notes');
    expect(find.text('Apuntes'), findsWidgets);
    expect(find.text('Sin apuntes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('notes-new-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('note-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un título para el apunte.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('note-title-field')), 'Célula');
    await tester.enterText(
      find.byKey(const Key('note-body-field')),
      'Mitocondria y núcleo.',
    );
    await tester.tap(find.byKey(const Key('note-subject-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biología').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('note-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Apunte guardado.'), findsOneWidget);
    expect(find.text('Célula'), findsOneWidget);
    expect(find.text('Mitocondria y núcleo.'), findsOneWidget);
    expect(find.text('Biología'), findsWidgets);
    await _flushSnackBar(tester);

    final noteRows = await tester.runAsync(
      () => harness.db.select(harness.db.notes).get(),
    );
    final noteId = noteRows!.single.id;
    expect(noteRows.single.subjectId, subjectId);

    await tester.tap(find.byKey(Key('note-attach-$noteId')));
    await tester.pumpAndSettle();
    expect(find.text('Archivo adjuntado.'), findsOneWidget);
    expect(find.text('resumen.txt'), findsOneWidget);
    await _flushSnackBar(tester);

    final attachmentRows = await tester.runAsync(
      () => harness.db.select(harness.db.attachments).get(),
    );
    final attachmentId = attachmentRows!.single.id;
    expect(attachmentRows.single.sizeBytes, 2);

    await tester.tap(find.byKey(Key('attachment-download-$attachmentId')));
    await tester.pumpAndSettle();
    expect(find.text('Archivo guardado en /tmp/resumen.txt.'), findsOneWidget);
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('attachment-delete-$attachmentId')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('attachment-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Adjunto eliminado.'), findsOneWidget);
    expect(find.text('resumen.txt'), findsNothing);
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('note-delete-$noteId')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar «Célula»?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('note-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Apunte eliminado.'), findsOneWidget);
    expect(find.byKey(Key('note-card-$noteId')), findsNothing);
  });

  testWidgets('focus timer starts, pauses, resets, and switches modes', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'focus-timer');
    expect(find.text('Temporizador de enfoque'), findsWidgets);
    expect(find.byKey(const Key('focus-clock')), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.byKey(const Key('focus-save-button')), findsNothing);

    await tester.tap(find.byKey(const Key('focus-toggle-button')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('24:59'), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-toggle-button')));
    await tester.pumpAndSettle();
    expect(find.text('24:59'), findsOneWidget);
    expect(find.text('Reanudar'), findsOneWidget);
    expect(find.byKey(const Key('focus-save-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-reset-button')));
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-mode-short')));
    await tester.pumpAndSettle();
    expect(find.text('05:00'), findsOneWidget);
    expect(find.byKey(const Key('focus-save-button')), findsNothing);
  });

  testWidgets('settings exports the active term as an .ics file', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.runAsync(() async {
      final periods = PeriodRepositoryImpl(harness.db.periodDao);
      final periodId = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: true,
      );
      final subjects = SubjectRepositoryImpl(harness.db);
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Historia',
        color: 0xFFE2A84B,
      );
      final schedule = ScheduleRepositoryImpl(harness.db);
      await schedule.createBlock(
        subjectId: subjectId,
        weekday: DateTime.monday,
        startMinute: 8 * 60,
        endMinute: 9 * 60,
      );
      final assessments = AssessmentRepositoryImpl(harness.db);
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.task,
        title: 'Ensayo',
        dueAt: DateTime(2026, 3, 20, 23, 59),
        isAllDay: false,
        priority: AssessmentPriority.high,
      );
    });

    String? exportedContent;
    String? exportedFilename;
    await tester.pumpWidget(
      buildTestApp(
        db: harness.db,
        prefs: harness.prefs,
        overrides: [
          icsFileSaverProvider.overrideWithValue(({
            required String content,
            required String filename,
          }) async {
            exportedContent = content;
            exportedFilename = filename;
            return '/tmp/$filename';
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-/settings')));
    await tester.pumpAndSettle();
    final exportRow = find.byKey(const Key('settings-export-row'));
    await tester.ensureVisible(exportRow);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Exportar calendario (.ics)'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(
      find.text('Calendario exportado en /tmp/studyboard-2026.ics'),
      findsOneWidget,
    );
    expect(exportedFilename, 'studyboard-2026.ics');
    expect(exportedContent, contains('BEGIN:VCALENDAR'));
    expect(exportedContent, contains('SUMMARY:Historia'));
    expect(exportedContent, contains('SUMMARY:Ensayo'));
  });
}
