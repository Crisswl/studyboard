import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/features/ai_scan/data/schedule_image_picker.dart';
import 'package:studyboard/features/ai_scan/domain/schedule_scan.dart';
import 'package:studyboard/features/ai_scan/domain/schedule_scanner.dart';
import 'package:studyboard/features/ai_scan/presentation/providers/scan_providers.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';
import 'package:studyboard/features/sync/data/sync_remote.dart';
import 'package:studyboard/features/sync/presentation/providers/sync_providers.dart';

import '../helpers/test_harness.dart';

class _FakeSyncRemote implements SyncRemote {
  Map<String, dynamic>? snapshot;
  Object? fetchError;
  int pushes = 0;

  @override
  Future<Map<String, dynamic>?> fetch() async {
    if (fetchError != null) throw fetchError!;
    return snapshot;
  }

  @override
  Future<void> push(Map<String, dynamic> snapshot) async {
    pushes += 1;
    this.snapshot = jsonDecode(jsonEncode(snapshot)) as Map<String, dynamic>;
  }

  @override
  Future<bool> ping() async {
    if (fetchError != null) throw fetchError!;
    return snapshot != null;
  }
}

class _FakeScanner implements ScheduleScanner {
  int calls = 0;
  String? lastApiKey;
  String? lastEndpoint;
  String? lastModel;
  List<ScannedClass> result = const [];

  @override
  Future<List<ScannedClass>> scan({
    required Uint8List imageBytes,
    required String mimeType,
    required String endpoint,
    required String model,
    required String apiKey,
  }) async {
    calls += 1;
    lastApiKey = apiKey;
    lastEndpoint = endpoint;
    lastModel = model;
    if (apiKey.trim().isEmpty) {
      throw const ScheduleScanException(ScheduleScanErrorKind.missingApiKey);
    }
    return result;
  }
}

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

Future<String> _seedPeriod(dynamic db, {String name = '2026'}) async {
  final periods = PeriodRepositoryImpl(db.periodDao);
  return periods.createPeriod(
    name: name,
    kind: AcademicPeriodKind.schoolYear,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    activate: true,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets('creates, edits, and deletes a study group with members', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    await tester.runAsync(() => _seedPeriod(harness.db));

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'study-groups');
    expect(find.text('Grupos de estudio'), findsWidgets);
    expect(find.text('Sin grupos'), findsOneWidget);

    await tester.tap(find.byKey(const Key('groups-new-button')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo grupo'), findsWidgets);
    await tester.tap(find.byKey(const Key('group-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre para el grupo.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('group-name-field')),
      'Equipo 3',
    );
    await tester.enterText(
      find.byKey(const Key('group-meeting-field')),
      'Jueves 18:00 · Biblioteca',
    );
    await tester.tap(find.byKey(const Key('group-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Grupo guardado.'), findsOneWidget);
    expect(find.text('Equipo 3'), findsOneWidget);
    expect(find.text('Jueves 18:00 · Biblioteca'), findsOneWidget);

    final groupRow = (await tester.runAsync(
      () => harness.db.select(harness.db.studyGroups).get(),
    ))!.single;
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('group-edit-${groupRow.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Editar grupo'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('group-name-field')),
      'Equipo Integrador',
    );
    await tester.tap(find.byKey(const Key('group-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Grupo guardado.'), findsOneWidget);
    expect(find.text('Equipo Integrador'), findsOneWidget);
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('group-add-member-${groupRow.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo integrante'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('member-name-field')), 'Ana');
    await tester.enterText(
      find.byKey(const Key('member-contact-field')),
      'ana@example.com',
    );
    await tester.tap(find.byKey(const Key('member-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Integrante agregado.'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('Integrantes (1)'), findsOneWidget);

    final memberRow = (await tester.runAsync(
      () => harness.db.select(harness.db.studyGroupMembers).get(),
    ))!.single;
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('member-remove-${memberRow.id}')));
    await tester.pumpAndSettle();
    expect(find.text('¿Quitar a «Ana»?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('member-remove-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Integrante eliminado.'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);
    expect(find.text('Integrantes (0)'), findsOneWidget);
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(Key('group-delete-${groupRow.id}')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar «Equipo Integrador»?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('group-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Grupo eliminado.'), findsOneWidget);
    expect(find.text('Sin grupos'), findsOneWidget);
  });

  testWidgets('sync page probes, syncs, reports errors, and clears config', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    final remote = _FakeSyncRemote();
    await tester.runAsync(() async {
      final periodId = await _seedPeriod(harness.db);
      await SubjectRepositoryImpl(
        harness.db,
      ).createSubject(periodId: periodId, name: 'Álgebra', color: 0xFF5481E6);
    });

    await tester.pumpWidget(
      buildTestApp(
        db: harness.db,
        prefs: harness.prefs,
        overrides: [syncRemoteFactoryProvider.overrideWithValue((_) => remote)],
      ),
    );
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'sync');
    expect(find.text('Sincronización autoalojable'), findsWidgets);
    expect(
      find.textContaining('StudyBoard no se conecta a nada por su cuenta'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('sync-url-field')),
      'https://sync.example/studyboard',
    );
    await tester.enterText(
      find.byKey(const Key('sync-token-field')),
      'secret-token',
    );
    await tester.tap(find.byKey(const Key('sync-probe-button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Conexión correcta. El servidor aún no tiene datos.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('sync-now-button')));
    await tester.pumpAndSettle();
    expect(find.text('Datos sincronizados.'), findsOneWidget);
    expect(
      find.textContaining(
        'Sincronización completada: 0 recibidos y 2 enviados.',
      ),
      findsWidgets,
    );
    expect(remote.pushes, 1);
    expect(remote.snapshot, isNotNull);
    expect(find.byKey(const Key('sync-last-synced')), findsOneWidget);
    await _flushSnackBar(tester);

    await tester.tap(find.byKey(const Key('sync-probe-button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Conexión correcta. El servidor ya tiene una copia.'),
      findsOneWidget,
    );

    remote.fetchError = const SyncException(SyncErrorKind.unauthorized);
    await tester.tap(find.byKey(const Key('sync-now-button')));
    await tester.pumpAndSettle();
    expect(find.text('El servidor rechazó el token.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sync-clear-button')));
    await tester.pumpAndSettle();
    expect(
      find.text('¿Borrar la configuración de sincronización?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('sync-clear-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.text('Configuración de sincronización borrada.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sync-last-synced')), findsNothing);
  });

  testWidgets('scans a timetable image, previews classes, and imports them', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    final periodId = (await tester.runAsync(() => _seedPeriod(harness.db)))!;
    final scanner = _FakeScanner()
      ..result = const [
        ScannedClass(
          subjectName: 'Redes',
          weekday: 1,
          startMinute: 480,
          endMinute: 570,
          room: 'Lab 2',
        ),
        ScannedClass(
          subjectName: 'Redes',
          weekday: 1,
          startMinute: 600,
          endMinute: 660,
        ),
        ScannedClass(
          subjectName: 'Física',
          weekday: 1,
          startMinute: 510,
          endMinute: 540,
        ),
      ];
    final pngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    );

    await tester.pumpWidget(
      buildTestApp(
        db: harness.db,
        prefs: harness.prefs,
        overrides: [
          scheduleScannerProvider.overrideWithValue(scanner),
          scheduleImagePickerProvider.overrideWithValue(
            () async => PickedScheduleImage(
              fileName: 'horario.png',
              mimeType: 'image/png',
              bytes: pngBytes,
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _openExploreModule(tester, 'ai-scan');
    expect(find.text('Escanear horario con IA'), findsWidgets);
    expect(
      find.textContaining('La imagen y la clave solo se envían al endpoint'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('scan-analyze-button')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('scan-pick-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scan-file-name')), findsOneWidget);
    expect(find.text('horario.png'), findsOneWidget);

    await tester.tap(find.byKey(const Key('scan-analyze-button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Escribe tu clave de API para continuar.'),
      findsOneWidget,
    );
    expect(scanner.calls, 1);

    await tester.enterText(
      find.byKey(const Key('scan-api-key-field')),
      'sk-test-key',
    );
    await tester.tap(find.byKey(const Key('scan-analyze-button')));
    await tester.pumpAndSettle();
    expect(scanner.lastApiKey, 'sk-test-key');
    expect(scanner.lastEndpoint, 'https://api.openai.com/v1');
    expect(scanner.lastModel, 'gpt-4o-mini');
    expect(find.text('Clases detectadas (3)'), findsOneWidget);
    expect(find.text('Redes'), findsNWidgets(2));
    expect(find.text('Lab 2'), findsOneWidget);
    expect(find.text('Física'), findsOneWidget);

    final importButton = find.byKey(const Key('scan-import-button'));
    await tester.ensureVisible(importButton);
    await tester.pumpAndSettle();
    await tester.tap(importButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Se importaron 2 clases y se omitieron 1. Materias nuevas: 1.'),
      findsWidgets,
    );
    final subjects = (await tester.runAsync(
      () => SubjectRepositoryImpl(harness.db).getForPeriod(periodId),
    ))!;
    expect(subjects.map((s) => s.name), ['Redes']);
    final blocks = (await tester.runAsync(
      () => harness.db.select(harness.db.classBlocks).get(),
    ))!;
    expect(blocks, hasLength(2));
    expect(blocks.map((b) => b.startMinute), containsAll([480, 600]));
    expect(blocks.every((b) => b.weekday == 1), isTrue);
    expect(find.text('Clases detectadas (3)'), findsNothing);
  });

  testWidgets('settings links to PDF import, groups, sync, and AI scan', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-/settings')));
    await tester.pumpAndSettle();
    for (final key in const [
      'settings-pdf-import-row',
      'settings-groups-row',
      'settings-sync-row',
      'settings-scan-row',
    ]) {
      final row = find.byKey(Key(key));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(row, findsOneWidget);
    }

    final scanRow = find.byKey(const Key('settings-scan-row'));
    await tester.ensureVisible(scanRow);
    await tester.pumpAndSettle();
    await tester.tap(scanRow);
    await tester.pumpAndSettle();
    expect(find.text('Escanear horario con IA'), findsWidgets);
  });
}
