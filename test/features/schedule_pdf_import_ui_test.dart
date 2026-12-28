import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/features/ai_scan/domain/schedule_scan.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/schedule_import/data/pdf_schedule_analyzer.dart';
import 'package:studyboard/features/schedule_import/data/pdf_schedule_extractor.dart';
import 'package:studyboard/features/schedule_import/data/schedule_pdf_picker.dart';
import 'package:studyboard/features/schedule_import/domain/pdf_schedule_parser.dart';
import 'package:studyboard/features/schedule_import/presentation/providers/pdf_import_providers.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

import '../helpers/test_harness.dart';

class _FakePicker {
  PickedSchedulePdf? picked;
  Object? error;
  int calls = 0;

  Future<PickedSchedulePdf?> call() async {
    calls += 1;
    if (error != null) throw error!;
    return picked;
  }
}

class _FakeAnalyzer implements SchedulePdfAnalyzer {
  ParsedSchedule result = const ParsedSchedule(classes: []);
  Object? error;
  Uint8List? lastBytes;
  int calls = 0;

  @override
  Future<ParsedSchedule> analyze(Uint8List bytes) async {
    calls += 1;
    lastBytes = bytes;
    if (error != null) throw error!;
    return result;
  }
}

ParsedScheduleClass _class(
  String subject,
  int weekday,
  int start,
  int end, {
  String? room,
  String? teacher,
  String? section,
}) {
  return ParsedScheduleClass(
    draft: ScannedClass(
      subjectName: subject,
      weekday: weekday,
      startMinute: start,
      endMinute: end,
      room: room,
      teacherName: teacher,
    ),
    section: section,
  );
}

ParsedSchedule _twoSections() => ParsedSchedule(
  sections: const ['Sección 001', 'Sección 002'],
  classes: [
    _class(
      'Redes',
      1,
      480,
      600,
      room: 'Lab 2',
      teacher: 'Dra. Ana Torres',
      section: 'Sección 001',
    ),
    _class('Cálculo', 2, 600, 720, section: 'Sección 001'),
    _class(
      'Física',
      3,
      420,
      540,
      room: 'Aula 1',
      teacher: 'Mtro. Luis Pérez',
      section: 'Sección 002',
    ),
    _class('Química', 4, 480, 600, section: 'Sección 002'),
  ],
);

Future<void> _useDesktop(WidgetTester tester) async {
  setTestWindow(tester, const Size(1440, 1000));
}

Future<void> _seedPeriod(
  WidgetTester tester,
  dynamic db, {
  String name = '2026',
}) async {
  await tester.runAsync(() async {
    final periods = PeriodRepositoryImpl(db.periodDao);
    await periods.createPeriod(
      name: name,
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      activate: true,
    );
  });
}

Future<void> _openImportPage(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-/settings')));
  await tester.pumpAndSettle();
  final row = find.byKey(const Key('settings-pdf-import-row'));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _flushSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets(
    'imports classes from a PDF preview, switching sections and removing one',
    (tester) async {
      await _useDesktop(tester);
      final harness = await createTestHarness();
      registerTestHarnessCleanup(tester, harness.db);
      final periodId = (await tester.runAsync(() async {
        final periods = PeriodRepositoryImpl(harness.db.periodDao);
        return periods.createPeriod(
          name: 'Otoño 2026',
          kind: AcademicPeriodKind.semester,
          startDate: DateTime(2026, 8, 1),
          endDate: DateTime(2026, 12, 15),
          activate: true,
        );
      }))!;

      final picker = _FakePicker()
        ..picked = PickedSchedulePdf(
          fileName: 'horario_buap.pdf',
          bytes: Uint8List.fromList([1, 2, 3, 4]),
        );
      final analyzer = _FakeAnalyzer()..result = _twoSections();

      await tester.pumpWidget(
        buildTestApp(
          db: harness.db,
          prefs: harness.prefs,
          overrides: [
            schedulePdfPickerProvider.overrideWithValue(picker.call),
            schedulePdfAnalyzerProvider.overrideWithValue(analyzer),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await _openImportPage(tester);
      expect(find.text('Importar horario desde PDF'), findsWidgets);
      expect(
        find.textContaining('El PDF se lee en tu dispositivo'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pdf-pick-button')), findsOneWidget);
      expect(find.text('Elegir PDF'), findsOneWidget);
      expect(find.byKey(const Key('pdf-import-button')), findsNothing);
      expect(find.byKey(const Key('pdf-file-name')), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
      expect(picker.calls, 1);
      expect(analyzer.calls, 1);
      expect(analyzer.lastBytes, [1, 2, 3, 4]);
      expect(find.byKey(const Key('pdf-file-name')), findsOneWidget);
      expect(find.text('horario_buap.pdf'), findsOneWidget);
      expect(find.text('Cambiar PDF'), findsOneWidget);
      expect(find.text('Clases detectadas (2)'), findsOneWidget);
      expect(find.text('Redes'), findsOneWidget);
      expect(find.text('Cálculo'), findsOneWidget);
      expect(find.text('Física'), findsNothing);
      expect(find.byKey(const Key('pdf-section-all')), findsOneWidget);
      expect(find.byKey(const Key('pdf-section-0')), findsOneWidget);
      expect(find.byKey(const Key('pdf-section-1')), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('pdf-section-1')));
      expect(find.text('Clases detectadas (2)'), findsOneWidget);
      expect(find.text('Física'), findsOneWidget);
      expect(find.text('Química'), findsOneWidget);
      expect(find.text('Redes'), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('pdf-section-all')));
      expect(find.text('Clases detectadas (4)'), findsOneWidget);
      expect(find.text('Redes'), findsOneWidget);
      expect(find.text('Física'), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('pdf-section-0')));
      expect(find.text('Clases detectadas (2)'), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const Key('scan-class-remove-Cálculo-2')),
      );
      expect(find.text('Clases detectadas (1)'), findsOneWidget);
      expect(find.text('Cálculo'), findsNothing);
      expect(find.text('Redes'), findsOneWidget);
      expect(find.text('Importar 1 clases'), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('pdf-import-button')));
      expect(
        find.text(
          'Se importaron 1 clases y se omitieron 0. Materias nuevas: 1.',
        ),
        findsWidgets,
      );
      expect(find.byKey(const Key('pdf-pick-button')), findsNothing);
      expect(find.byKey(const Key('nav-/schedule')), findsOneWidget);

      final subjects = (await tester.runAsync(
        () => SubjectRepositoryImpl(harness.db).getForPeriod(periodId),
      ))!;
      expect(subjects.map((s) => s.name), ['Redes']);
      expect(subjects.single.teacherName, 'Dra. Ana Torres');
      final blocks = (await tester.runAsync(
        () => harness.db.select(harness.db.classBlocks).get(),
      ))!;
      expect(blocks, hasLength(1));
      expect(blocks.single.weekday, 1);
      expect(blocks.single.startMinute, 480);
      expect(blocks.single.endMinute, 600);
      expect(blocks.single.room, 'Lab 2');
      await _flushSnackBar(tester);
    },
  );

  testWidgets(
    'shows specific errors for scanned, invalid and unreadable PDFs',
    (tester) async {
      await _useDesktop(tester);
      final harness = await createTestHarness();
      registerTestHarnessCleanup(tester, harness.db);
      await _seedPeriod(tester, harness.db);

      final picker = _FakePicker()
        ..picked = PickedSchedulePdf(
          fileName: 'escaneado.pdf',
          bytes: Uint8List.fromList([37, 80, 68, 70]),
        );
      final analyzer = _FakeAnalyzer()
        ..error = const PdfScheduleException(PdfScheduleError.noText);

      await tester.pumpWidget(
        buildTestApp(
          db: harness.db,
          prefs: harness.prefs,
          overrides: [
            schedulePdfPickerProvider.overrideWithValue(picker.call),
            schedulePdfAnalyzerProvider.overrideWithValue(analyzer),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openImportPage(tester);

      await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
      expect(find.byKey(const Key('pdf-error')), findsOneWidget);
      expect(
        find.textContaining('Este PDF no tiene texto seleccionable'),
        findsOneWidget,
      );
      expect(find.text('escaneado.pdf'), findsOneWidget);
      expect(find.byKey(const Key('pdf-import-button')), findsNothing);
      expect(find.byKey(const Key('pdf-notice')), findsNothing);

      analyzer.error = const PdfScheduleException(PdfScheduleError.notPdf);
      picker.picked = PickedSchedulePdf(
        fileName: 'notas.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
      expect(find.text('El archivo no es un PDF válido.'), findsOneWidget);
      expect(find.text('notas.pdf'), findsOneWidget);

      analyzer.error = null;
      analyzer.result = const ParsedSchedule(classes: []);
      picker.picked = PickedSchedulePdf(
        fileName: 'sin_clases.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
      expect(find.byKey(const Key('pdf-error')), findsNothing);
      expect(find.byKey(const Key('pdf-notice')), findsOneWidget);
      expect(
        find.textContaining('No se encontraron clases en este PDF'),
        findsOneWidget,
      );
      expect(find.text('Clases detectadas (0)'), findsNothing);

      picker.error = StateError('picker unavailable');
      await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
      expect(find.byKey(const Key('pdf-error')), findsOneWidget);
      expect(
        find.text('No se pudo abrir el selector de archivos.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('refuses to import when there is no active period', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    final picker = _FakePicker()
      ..picked = PickedSchedulePdf(
        fileName: 'horario.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
    final analyzer = _FakeAnalyzer()
      ..result = ParsedSchedule(
        classes: [_class('Redes', 1, 480, 540, room: 'Lab 2')],
      );

    await tester.pumpWidget(
      buildTestApp(
        db: harness.db,
        prefs: harness.prefs,
        overrides: [
          schedulePdfPickerProvider.overrideWithValue(picker.call),
          schedulePdfAnalyzerProvider.overrideWithValue(analyzer),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _openImportPage(tester);

    await _tapVisible(tester, find.byKey(const Key('pdf-pick-button')));
    expect(find.text('Clases detectadas (1)'), findsOneWidget);
    expect(
      find.text('Crea un periodo activo para importar las clases.'),
      findsOneWidget,
    );

    await _tapVisible(tester, find.byKey(const Key('pdf-import-button')));
    expect(find.byKey(const Key('pdf-error')), findsOneWidget);
    expect(
      find.text('Crea un periodo activo antes de importar.'),
      findsWidgets,
    );
    expect(find.byKey(const Key('pdf-pick-button')), findsOneWidget);

    final blocks = (await tester.runAsync(
      () => harness.db.select(harness.db.classBlocks).get(),
    ))!;
    expect(blocks, isEmpty);
    await _flushSnackBar(tester);
  });
}
