import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/core/database/database_exceptions.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/periods/domain/period_repository.dart';
import 'package:uuid/uuid.dart';

void main() {
  late AppDatabase db;
  late PeriodRepositoryImpl repository;
  final fixedNow = DateTime.utc(2026, 12, 21, 12);
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = PeriodRepositoryImpl(db.periodDao, now: () => fixedNow);
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> create({
    String name = '2026-2027',
    AcademicPeriodKind kind = AcademicPeriodKind.schoolYear,
    DateTime? start,
    DateTime? end,
    bool activate = false,
  }) {
    return repository.createPeriod(
      name: name,
      kind: kind,
      startDate: start ?? DateTime(2026, 8, 24),
      endDate: end ?? DateTime(2027, 6, 30),
      activate: activate,
    );
  }

  Future<void> addSubject(String periodId) async {
    final nowMs = fixedNow.millisecondsSinceEpoch;
    await db
        .into(db.subjects)
        .insert(
          SubjectsCompanion.insert(
            id: uuid.v7(),
            periodId: periodId,
            name: 'Cálculo',
            color: 0xFF3662E3,
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
  }

  group('createPeriod', () {
    test('trims the name, stores date-only strings, and activates the first '
        'period automatically', () async {
      final id = await create(
        name: '  2026-2027  ',
        start: DateTime(2026, 8, 24, 15, 45),
        end: DateTime(2027, 6, 30, 23, 59),
      );

      final row = await db.periodDao.getById(id);
      expect(row, isNotNull);
      expect(row!.name, '2026-2027');
      expect(row.kind, 'school_year');
      expect(row.startDate, '2026-08-24');
      expect(row.endDate, '2027-06-30');
      expect(row.isActive, isTrue);
      expect(row.createdAt, fixedNow.millisecondsSinceEpoch);
      expect(row.updatedAt, fixedNow.millisecondsSinceEpoch);
      expect(row.deletedAt, isNull);

      final mapped = await repository.getById(id);
      expect(mapped!.startDate, DateTime(2026, 8, 24));
      expect(mapped.endDate, DateTime(2027, 6, 30));
      expect(mapped.kind, AcademicPeriodKind.schoolYear);
    });

    test(
      'keeps only one active period across creates and explicit switches',
      () async {
        final first = await create(name: '2025-2026');
        final second = await create(
          name: '2026-1',
          kind: AcademicPeriodKind.semester,
          start: DateTime(2026, 1, 12),
          end: DateTime(2026, 6, 19),
        );

        // Creating without activate=true never steals the active flag.
        var all = await repository.watchAll().first;
        expect(all.firstWhere((p) => p.id == first).isActive, isTrue);
        expect(all.firstWhere((p) => p.id == second).isActive, isFalse);

        final third = await create(
          name: '2026-2',
          kind: AcademicPeriodKind.semester,
          start: DateTime(2026, 8, 10),
          end: DateTime(2026, 12, 18),
          activate: true,
        );
        all = await repository.watchAll().first;
        expect(all.where((p) => p.isActive).map((p) => p.id), [third]);

        await repository.setActive(second);
        all = await repository.watchAll().first;
        expect(all.where((p) => p.isActive).map((p) => p.id), [second]);
        expect((await repository.watchActive().first)!.id, second);
      },
    );

    test('rejects missing, too long, duplicate, and inverted inputs', () async {
      await expectLater(
        create(name: '   '),
        throwsA(
          isA<PeriodValidationException>().having(
            (e) => e.error,
            'error',
            PeriodValidationError.emptyName,
          ),
        ),
      );
      await expectLater(
        create(name: 'a' * 81),
        throwsA(
          isA<PeriodValidationException>().having(
            (e) => e.error,
            'error',
            PeriodValidationError.nameTooLong,
          ),
        ),
      );
      await expectLater(
        create(start: DateTime(2026, 8, 24), end: DateTime(2026, 8, 23)),
        throwsA(
          isA<PeriodValidationException>().having(
            (e) => e.error,
            'error',
            PeriodValidationError.invalidDateRange,
          ),
        ),
      );

      await create(name: '2026-2027');
      await expectLater(
        create(name: '  2026-2027 '),
        throwsA(
          isA<PeriodValidationException>().having(
            (e) => e.error,
            'error',
            PeriodValidationError.duplicateName,
          ),
        ),
      );
      expect((await repository.watchAll().first), hasLength(1));
    });

    test(
      'normalizes ISO date strings for single-digit months and days',
      () async {
        final id = await create(
          name: 'Corto',
          kind: AcademicPeriodKind.other,
          start: DateTime(2026, 1, 5),
          end: DateTime(2026, 1, 5),
        );
        final row = await db.periodDao.getById(id);
        expect(row!.startDate, '2026-01-05');
        expect(row.endDate, '2026-01-05');
      },
    );
  });

  group('updatePeriod', () {
    test(
      'updates fields, allows keeping its own name, and rejects duplicates',
      () async {
        final first = await create(name: '2026-1');
        final second = await create(
          name: '2026-2',
          start: DateTime(2026, 8, 10),
          end: DateTime(2026, 12, 18),
        );

        await repository.updatePeriod(
          id: first,
          name: '2026-1',
          kind: AcademicPeriodKind.trimester,
          startDate: DateTime(2026, 1, 12),
          endDate: DateTime(2026, 4, 3),
        );
        final updated = await repository.getById(first);
        expect(updated!.kind, AcademicPeriodKind.trimester);
        expect(updated.endDate, DateTime(2026, 4, 3));
        expect(updated.isActive, isTrue);

        await expectLater(
          repository.updatePeriod(
            id: second,
            name: '2026-1',
            kind: AcademicPeriodKind.semester,
            startDate: DateTime(2026, 8, 10),
            endDate: DateTime(2026, 12, 18),
          ),
          throwsA(isA<PeriodValidationException>()),
        );
        await expectLater(
          repository.updatePeriod(
            id: 'missing',
            name: 'Nuevo',
            kind: AcademicPeriodKind.other,
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 1, 2),
          ),
          throwsA(isA<PeriodNotFoundException>()),
        );
      },
    );
  });

  group('soft delete', () {
    test(
      'deleting the active period promotes the most recent remaining one',
      () async {
        final oldest = await create(
          name: '2024',
          start: DateTime(2024, 1, 1),
          end: DateTime(2024, 12, 1),
        );
        final middle = await create(
          name: '2025',
          start: DateTime(2025, 1, 1),
          end: DateTime(2025, 12, 1),
          activate: true,
        );
        final newest = await create(
          name: '2026',
          start: DateTime(2026, 1, 1),
          end: DateTime(2026, 12, 1),
        );

        await repository.deletePeriod(middle);

        final row = await db.periodDao.getById(middle);
        expect(row, isNull);
        final raw = await db.select(db.academicPeriods).get();
        final deleted = raw.firstWhere((p) => p.id == middle);
        expect(deleted.deletedAt, fixedNow.millisecondsSinceEpoch);
        expect(deleted.isActive, isFalse);

        final active = await repository.watchActive().first;
        expect(active!.id, newest);
        expect(active.name, '2026');
        expect(
          (await repository.watchAll().first).map((p) => p.id),
          containsAll([oldest, newest]),
        );
      },
    );

    test(
      'deleting a non-active period leaves the active one untouched',
      () async {
        final first = await create(
          name: 'A',
          start: DateTime(2026, 1, 1),
          end: DateTime(2026, 2, 1),
        );
        final second = await create(
          name: 'B',
          start: DateTime(2026, 3, 1),
          end: DateTime(2026, 4, 1),
        );

        await repository.deletePeriod(second);

        expect((await repository.watchActive().first)!.id, first);
        expect(await repository.watchAll().first, hasLength(1));
      },
    );

    test('refuses to delete a period with live subjects', () async {
      final periodId = await create();
      await addSubject(periodId);

      await expectLater(
        repository.deletePeriod(periodId),
        throwsA(isA<PeriodHasSubjectsException>()),
      );
      final stillThere = await repository.getById(periodId);
      expect(stillThere, isNotNull);
      expect(stillThere!.isActive, isTrue);
    });

    test('allows deleting once its subjects are soft-deleted', () async {
      final periodId = await create();
      await addSubject(periodId);
      await (db.update(
        db.subjects,
      )..where((t) => t.periodId.equals(periodId))).write(
        SubjectsCompanion(deletedAt: Value(fixedNow.millisecondsSinceEpoch)),
      );

      await repository.deletePeriod(periodId);

      expect(await repository.watchAll().first, isEmpty);
      expect(await repository.watchActive().first, isNull);
    });

    test('deleting the only period leaves no active period', () async {
      final id = await create();
      await repository.deletePeriod(id);
      expect(await repository.watchActive().first, isNull);
    });

    test('throws PeriodNotFoundException for unknown ids', () async {
      await expectLater(
        repository.deletePeriod('missing'),
        throwsA(isA<PeriodNotFoundException>()),
      );
    });
  });

  group('database constraints', () {
    AcademicPeriodsCompanion rawPeriod({
      required String id,
      required String start,
      required String end,
      String kind = 'semester',
      bool active = false,
    }) {
      final nowMs = fixedNow.millisecondsSinceEpoch;
      return AcademicPeriodsCompanion.insert(
        id: id,
        name: id,
        kind: Value(kind),
        startDate: start,
        endDate: end,
        isActive: Value(active),
        createdAt: nowMs,
        updatedAt: nowMs,
      );
    }

    test('rejects inverted dates and unknown kinds at SQL level', () async {
      await expectLater(
        db
            .into(db.academicPeriods)
            .insert(
              rawPeriod(
                id: 'bad-range',
                start: '2026-05-01',
                end: '2026-04-01',
              ),
            ),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        db
            .into(db.academicPeriods)
            .insert(
              rawPeriod(
                id: 'bad-kind',
                start: '2026-01-01',
                end: '2026-05-01',
                kind: 'bimester',
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'enforces at most one active period with a partial unique index',
      () async {
        await db
            .into(db.academicPeriods)
            .insert(
              rawPeriod(
                id: 'active-1',
                start: '2026-01-01',
                end: '2026-05-01',
                active: true,
              ),
            );
        await expectLater(
          db
              .into(db.academicPeriods)
              .insert(
                rawPeriod(
                  id: 'active-2',
                  start: '2026-06-01',
                  end: '2026-10-01',
                  active: true,
                ),
              ),
          throwsA(isA<Exception>()),
        );
      },
    );
  });
}
