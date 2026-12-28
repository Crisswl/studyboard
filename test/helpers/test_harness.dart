import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyboard/app/study_board_app.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/core/database/database_provider.dart';
import 'package:studyboard/core/preferences/app_preferences.dart';

/// Loads the bundled Plus Jakarta Sans weights so widget tests lay out text
/// with the real metrics instead of the default square test font.
Future<void> loadTestFonts() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final weight in const [
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
  ]) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await loader.load();
}

/// Creates an in-memory database and mock preferences wired into the app.
Future<({AppDatabase db, SharedPreferences prefs})> createTestHarness({
  Map<String, Object> initialPreferences = const {},
}) async {
  // Each widget test opens its own isolated in-memory database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // Pin Spanish by default so expectations are independent of the host locale.
  SharedPreferences.setMockInitialValues({
    AppPreferencesController.languageKey: 'es',
    ...initialPreferences,
  });
  final prefs = await SharedPreferences.getInstance();
  // Closing streams synchronously avoids Drift's event-loop timers lingering
  // after tests, which `testWidgets` reports as pending timers.
  final db = AppDatabase.forTesting(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  return (db: db, prefs: prefs);
}

Widget buildTestApp({
  required AppDatabase db,
  required SharedPreferences prefs,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      ...overrides,
    ],
    child: const StudyBoardApp(),
  );
}

/// Unmounts the app and closes the in-memory database after a widget test.
/// Unmounting first releases Riverpod's watched queries, and `runAsync` lets
/// Drift's real async close finish instead of waiting inside fake async.
void registerTestHarnessCleanup(WidgetTester tester, AppDatabase db) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(db.close);
  });
}

/// Sets a deterministic window size for a widget test.
void setTestWindow(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
