import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyboard/core/widgets/choice_pill.dart';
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

Future<String> _createPeriod(dynamic harness) async {
  final periods = PeriodRepositoryImpl(harness.db.periodDao);
  return periods.createPeriod(
    name: '2026',
    kind: AcademicPeriodKind.schoolYear,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    activate: true,
  );
}

Future<void> _setWeekdays(WidgetTester tester, Set<int> days) async {
  for (var day = 1; day <= 7; day++) {
    final pill = tester.widget<ChoicePill>(
      find.byKey(Key('class-weekday-$day')),
    );
    if (pill.selected != days.contains(day)) {
      await tester.tap(find.byKey(Key('class-weekday-$day')));
      await tester.pumpAndSettle();
    }
  }
}

String _fieldText(WidgetTester tester, String key) {
  return tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadTestFonts();
  });

  testWidgets('creates classes and new subjects from the class form', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    await tester.runAsync(() async {
      await _createPeriod(harness);
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/schedule')));
    await tester.pumpAndSettle();
    expect(find.text('Tu horario está vacío'), findsOneWidget);

    // With no subjects, "New class" still opens a form where the subject can
    // be typed directly.
    await tester.tap(find.byKey(const Key('schedule-new-button')));
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'class-subject-field'), isEmpty);
    await tester.enterText(
      find.byKey(const Key('class-subject-field')),
      'Matemáticas',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('class-subject-create-hint')), findsOneWidget);
    expect(find.text('Se creará la materia «Matemáticas».'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('class-room-field')),
      'Aula 101',
    );
    await _setWeekdays(tester, const {1});
    await tester.tap(find.byKey(const Key('class-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Clase guardada.'), findsOneWidget);

    final firstRows = await tester.runAsync(() async {
      final subjects = await harness.db.select(harness.db.subjects).get();
      final blocks = await harness.db.select(harness.db.classBlocks).get();
      return (subjects, blocks);
    });
    final subjects = firstRows!.$1;
    final blocks = firstRows.$2;
    expect(subjects, hasLength(1));
    expect(subjects.single.name, 'Matemáticas');
    expect(blocks, hasLength(1));
    expect(blocks.single.subjectId, subjects.single.id);
    expect(blocks.single.weekday, 1);
    expect(blocks.single.room, 'Aula 101');

    await _flushSnackBar(tester);

    // Reopening a new class form starts clean and lists the existing subject.
    await tester.tap(find.byKey(const Key('schedule-new-button')));
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'class-subject-field'), isEmpty);
    expect(_fieldText(tester, 'class-room-field'), isEmpty);
    await tester.tap(
      find.byKey(Key('class-subject-option-${subjects.single.id}')),
    );
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'class-subject-field'), 'Matemáticas');
    expect(find.byKey(const Key('class-subject-create-hint')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('class-room-field')),
      'Aula 202',
    );
    await _setWeekdays(tester, const {2});
    await tester.tap(find.byKey(const Key('class-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Clase guardada.'), findsOneWidget);

    final secondRows = await tester.runAsync(() async {
      final subjects = await harness.db.select(harness.db.subjects).get();
      final blocks = await harness.db.select(harness.db.classBlocks).get();
      return (subjects, blocks);
    });
    expect(secondRows!.$1, hasLength(1));
    expect(secondRows.$2, hasLength(2));
    expect(
      secondRows.$2.map((b) => b.room),
      containsAll(['Aula 101', 'Aula 202']),
    );

    await _flushSnackBar(tester);
    await tester.tap(find.byKey(const Key('schedule-new-button')));
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'class-subject-field'), isEmpty);
    expect(_fieldText(tester, 'class-room-field'), isEmpty);
  });

  testWidgets('quick add creates a subject and cleans it up on overlap', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    late final String periodId;
    await tester.runAsync(() async {
      periodId = await _createPeriod(harness);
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
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/schedule')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('global-add-fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick-add-class')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('class-subject-field')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('class-subject-field')),
      'Química',
    );
    await tester.enterText(find.byKey(const Key('class-room-field')), 'Lab 1');
    await _setWeekdays(tester, const {1});
    await tester.tap(find.byKey(const Key('class-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Se cruza con otra clase en: lunes.'), findsOneWidget);

    // The failed save must not leave the newly created subject behind.
    final afterFailure = await tester.runAsync(
      () => (harness.db.select(
        harness.db.subjects,
      )..where((t) => t.deletedAt.isNull())).get(),
    );
    expect(afterFailure!.map((s) => s.name), ['Historia']);

    // Moving the class to another day succeeds and creates the subject once.
    await _setWeekdays(tester, const {2});
    await tester.tap(find.byKey(const Key('class-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Clase guardada.'), findsOneWidget);

    final rows = await tester.runAsync(() async {
      final subjects = await (harness.db.select(
        harness.db.subjects,
      )..where((t) => t.deletedAt.isNull())).get();
      final blocks = await harness.db.select(harness.db.classBlocks).get();
      return (subjects, blocks);
    });
    expect(rows!.$1.map((s) => s.name), containsAll(['Historia', 'Química']));
    expect(rows.$1, hasLength(2));
    expect(rows.$2, hasLength(2));
    final chemistry = rows.$1.singleWhere((s) => s.name == 'Química');
    final createdBlock = rows.$2.singleWhere(
      (b) => b.subjectId == chemistry.id,
    );
    expect(createdBlock.weekday, 2);
    expect(createdBlock.room, 'Lab 1');
  });

  testWidgets('edits a class prefilled and can switch it to a new subject', (
    tester,
  ) async {
    await _useDesktop(tester);
    final harness = await createTestHarness();
    registerTestHarnessCleanup(tester, harness.db);
    late final String periodId;
    late final String historyId;
    await tester.runAsync(() async {
      periodId = await _createPeriod(harness);
      final subjects = SubjectRepositoryImpl(harness.db);
      historyId = await subjects.createSubject(
        periodId: periodId,
        name: 'Historia',
        color: 0xFFE2A84B,
      );
      final schedule = ScheduleRepositoryImpl(harness.db);
      await schedule.createBlock(
        subjectId: historyId,
        weekday: DateTime.monday,
        startMinute: 8 * 60,
        endMinute: 9 * 60,
        room: 'Aula 1',
      );
    });

    await tester.pumpWidget(buildTestApp(db: harness.db, prefs: harness.prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-/schedule')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('schedule-view-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('schedule-day-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aula 1'));
    await tester.pumpAndSettle();

    expect(find.text('Editar clase'), findsWidgets);
    expect(_fieldText(tester, 'class-subject-field'), 'Historia');
    expect(_fieldText(tester, 'class-room-field'), 'Aula 1');

    await tester.enterText(
      find.byKey(const Key('class-subject-field')),
      'Física',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('class-subject-create-hint')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('class-room-field')), 'Aula 2');
    await tester.tap(find.byKey(const Key('class-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Clase guardada.'), findsOneWidget);

    final rows = await tester.runAsync(() async {
      final subjects = await harness.db.select(harness.db.subjects).get();
      final blocks = await harness.db.select(harness.db.classBlocks).get();
      return (subjects, blocks);
    });
    expect(rows!.$1.map((s) => s.name), containsAll(['Historia', 'Física']));
    expect(rows.$1, hasLength(2));
    final physics = rows.$1.singleWhere((s) => s.name == 'Física');
    expect(rows.$2, hasLength(1));
    expect(rows.$2.single.subjectId, physics.id);
    expect(rows.$2.single.room, 'Aula 2');
  });
  testWidgets(
    'creates one class on several days and reports conflicting days',
    (tester) async {
      await _useDesktop(tester);
      final harness = await createTestHarness();
      registerTestHarnessCleanup(tester, harness.db);
      await tester.runAsync(() async {
        await _createPeriod(harness);
      });

      await tester.pumpWidget(
        buildTestApp(db: harness.db, prefs: harness.prefs),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav-/schedule')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('schedule-new-button')));
      await tester.pumpAndSettle();
      expect(find.text('Días'), findsOneWidget);
      expect(find.text('Elige uno o varios días.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('class-subject-field')),
        'Matemáticas',
      );
      await _setWeekdays(tester, const {});
      await tester.tap(find.byKey(const Key('class-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Elige al menos un día para la clase.'), findsOneWidget);

      await _setWeekdays(tester, const {1, 3});
      await tester.enterText(
        find.byKey(const Key('class-room-field')),
        'Aula 101',
      );
      await tester.tap(find.byKey(const Key('class-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Clase guardada.'), findsOneWidget);

      final rows = await tester.runAsync(() async {
        final subjects = await harness.db.select(harness.db.subjects).get();
        final blocks = await harness.db.select(harness.db.classBlocks).get();
        return (subjects, blocks);
      });
      final subjects = rows!.$1;
      final blocks = rows.$2;
      expect(subjects, hasLength(1));
      expect(blocks, hasLength(2));
      expect(blocks.map((b) => b.weekday).toList()..sort(), [1, 3]);
      expect(blocks.every((b) => b.subjectId == subjects.single.id), isTrue);
      expect(
        blocks.every(
          (b) =>
              b.startMinute == 480 &&
              b.endMinute == 570 &&
              b.room == 'Aula 101',
        ),
        isTrue,
      );

      await _flushSnackBar(tester);

      // Both conflicting days are reported and nothing is partially created.
      await tester.tap(find.byKey(const Key('schedule-new-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('class-subject-field')),
        'Química',
      );
      await _setWeekdays(tester, const {1, 3});
      await tester.tap(find.byKey(const Key('class-save-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Se cruza con otra clase en: lunes, miércoles.'),
        findsOneWidget,
      );
      final afterOverlap = await tester.runAsync(() async {
        final liveSubjects = await (harness.db.select(
          harness.db.subjects,
        )..where((t) => t.deletedAt.isNull())).get();
        final blocks = await harness.db.select(harness.db.classBlocks).get();
        return (liveSubjects, blocks);
      });
      expect(afterOverlap!.$1.map((s) => s.name), ['Matemáticas']);
      expect(afterOverlap.$2, hasLength(2));

      // Changing the selection to Friday only creates the missing block.
      await _setWeekdays(tester, const {5});
      await tester.tap(find.byKey(const Key('class-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Clase guardada.'), findsOneWidget);
      final finalRows = await tester.runAsync(() async {
        final liveSubjects = await (harness.db.select(
          harness.db.subjects,
        )..where((t) => t.deletedAt.isNull())).get();
        final blocks = await harness.db.select(harness.db.classBlocks).get();
        return (liveSubjects, blocks);
      });
      expect(
        finalRows!.$1.map((s) => s.name),
        containsAll(['Matemáticas', 'Química']),
      );
      expect(finalRows.$1, hasLength(2));
      expect(finalRows.$2, hasLength(3));
      final chemistry = finalRows.$1.singleWhere((s) => s.name == 'Química');
      expect(
        finalRows.$2.where((b) => b.subjectId == chemistry.id).single.weekday,
        5,
      );
    },
  );
}
