import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/core/preferences/app_preferences.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';

import 'helpers/test_harness.dart';

Future<void> _useDesktop(WidgetTester tester) async {
  setTestWindow(tester, const Size(1440, 1000));
}

Future<void> _useMobile(WidgetTester tester) async {
  setTestWindow(tester, const Size(390, 844));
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

  testWidgets('desktop shell shows the home empty state, rail, and quick add', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    expect(find.text('Empieza por tu periodo académico'), findsOneWidget);
    expect(find.text('Crear periodo'), findsOneWidget);
    expect(find.text('Sin periodo'), findsOneWidget);
    expect(find.byKey(const Key('sidebar-period-selector')), findsOneWidget);
    expect(find.byKey(const Key('global-add-fab')), findsOneWidget);

    // Right rail is shown on wide desktop screens.
    expect(find.text('Nada programado'), findsOneWidget);
    expect(find.text('No hay eventos en este día.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('global-add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué quieres agregar?'), findsOneWidget);
    expect(find.byKey(const Key('quick-add-period')), findsOneWidget);
    expect(find.byKey(const Key('quick-add-subject')), findsOneWidget);
    expect(find.byKey(const Key('quick-add-task')), findsOneWidget);
    expect(find.byKey(const Key('quick-add-exam')), findsOneWidget);
    expect(find.byKey(const Key('quick-add-reminder')), findsOneWidget);
    expect(find.byKey(const Key('quick-add-class')), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué quieres agregar?'), findsNothing);
  });

  testWidgets('creates, edits, and deletes a term through the UI', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    // Open the form from the home hero and submit it empty first.
    await tester.tap(find.byKey(const Key('home-hero-button')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo periodo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('period-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre para el periodo.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('period-name-field')),
      '2026-2027',
    );
    await tester.tap(find.byKey(const Key('period-kind-school_year')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('period-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Periodo guardado.'), findsOneWidget);
    final rows = await harness.db.select(harness.db.academicPeriods).get();
    expect(rows, hasLength(1));
    final periodId = rows.single.id;
    expect(rows.single.name, '2026-2027');
    expect(rows.single.kind, 'school_year');
    expect(rows.single.isActive, isTrue);

    // Home reacts to the new active term.
    expect(find.text('Hoy no hay clases'), findsOneWidget);
    expect(find.text('2026-2027'), findsWidgets);
    await _flushSnackBar(tester);

    // Navigate to Settings > Academic terms.
    await tester.tap(find.byKey(const Key('nav-/settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-periods-row')), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-periods-row')));
    await tester.pumpAndSettle();

    expect(find.byKey(Key('period-card-$periodId')), findsOneWidget);
    expect(find.text('Activo'), findsOneWidget);

    // Edit the term name.
    await tester.tap(find.byKey(Key('period-menu-$periodId')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar periodo'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('period-name-field')),
      '2026-2027 ajustado',
    );
    await tester.tap(find.byKey(const Key('period-save-button')));
    await tester.pumpAndSettle();
    // The new name shows up on the card, sidebar selector, and period pill.
    expect(find.text('2026-2027 ajustado'), findsWidgets);
    await _flushSnackBar(tester);

    // Delete the term and confirm.
    await tester.tap(find.byKey(Key('period-menu-$periodId')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar «2026-2027 ajustado»?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('period-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Periodo eliminado.'), findsOneWidget);
    expect(find.byKey(Key('period-card-$periodId')), findsNothing);
    expect(find.text('Empieza por tu periodo académico'), findsOneWidget);
    final afterDelete = await harness.db
        .select(harness.db.academicPeriods)
        .get();
    expect(afterDelete.single.deletedAt, isNotNull);
    await _flushSnackBar(tester);
  });

  testWidgets('period picker activates another term and validates duplicates', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    final repository = PeriodRepositoryImpl(harness.db.periodDao);
    // Drift transactions run real async work; drive them outside fake async.
    late final String first;
    late final String second;
    await tester.runAsync(() async {
      first = await repository.createPeriod(
        name: '2026-1',
        kind: AcademicPeriodKind.semester,
        startDate: DateTime(2026, 1, 12),
        endDate: DateTime(2026, 6, 19),
        activate: false,
      );
      second = await repository.createPeriod(
        name: '2026-2',
        kind: AcademicPeriodKind.semester,
        startDate: DateTime(2026, 8, 10),
        endDate: DateTime(2026, 12, 18),
        activate: false,
      );
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sidebar-period-selector')));
    await tester.pumpAndSettle();
    expect(find.text('Tus periodos'), findsOneWidget);
    await tester.tap(find.byKey(Key('period-option-$second')));
    await tester.pumpAndSettle();

    expect(find.text('Periodo activado.'), findsOneWidget);
    final activeId = await tester.runAsync(
      () async => (await repository.watchActive().first)!.id,
    );
    expect(activeId, second);
    final firstPeriod = await tester.runAsync(() => repository.getById(first));
    expect(firstPeriod!.isActive, isFalse);
    await _flushSnackBar(tester);

    // Open the new-term form from the picker and try a duplicate name.
    await tester.tap(find.byKey(const Key('sidebar-period-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('period-picker-new')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('period-name-field')),
      ' 2026-1 ',
    );
    await tester.tap(find.byKey(const Key('period-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Ya existe un periodo con ese nombre.'), findsOneWidget);
    final all = await tester.runAsync(() => repository.watchAll().first);
    expect(all, hasLength(2));
  });

  testWidgets('mobile shell uses a drawer, bottom navigation, and FAB', (
    tester,
  ) async {
    await _useMobile(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('bottom-nav-/')), findsOneWidget);
    expect(find.byKey(const Key('nav-/')), findsNothing);
    expect(find.byKey(const Key('mobile-menu-button')), findsOneWidget);
    expect(find.byKey(const Key('global-add-fab')), findsOneWidget);
    expect(find.text('Empieza por tu periodo académico'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mobile-menu-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav-/settings')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-/settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-periods-row')), findsOneWidget);
    expect(find.byKey(const Key('nav-/settings')), findsNothing);

    await tester.tap(find.byKey(const Key('settings-periods-row')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('period-new-button')), findsOneWidget);
    expect(find.byKey(const Key('global-add-fab')), findsNothing);
  });

  testWidgets('settings change language and theme and persist them', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/settings')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('language-option-en')));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    // Section labels are rendered uppercased.
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(harness.prefs.getString(AppPreferencesController.languageKey), 'en');

    await tester.tap(find.byKey(const Key('theme-option-light')));
    await tester.pumpAndSettle();
    expect(harness.prefs.getString(AppPreferencesController.themeKey), 'light');
    final context = tester.element(
      find.byKey(const Key('settings-periods-row')),
    );
    expect(Theme.of(context).brightness, Brightness.light);
    expect(find.text('No account, no cloud'), findsOneWidget);
  });

  testWidgets('explore navigates to available modules and labels the rest', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/explore')));
    await tester.pumpAndSettle();

    expect(find.text('Acceso rápido'), findsOneWidget);
    expect(find.text('Año académico'), findsOneWidget);
    expect(find.text('Fase 2'), findsNothing);
    expect(find.text('Fase 3'), findsNothing);

    await tester.tap(find.byKey(const Key('explore-periods')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('period-new-button')), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/explore')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('explore-grades')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('explore-grades')));
    await tester.pumpAndSettle();
    expect(find.text('Calificaciones'), findsWidgets);
    expect(find.byKey(const Key('explore-grades')), findsNothing);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('explore-study-groups')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('explore-study-groups')));
    await tester.pumpAndSettle();
    expect(find.text('Grupos de estudio'), findsWidgets);
    expect(find.byKey(const Key('groups-new-button')), findsOneWidget);
    expect(find.byKey(const Key('explore-study-groups')), findsNothing);
  });
}
