import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/database/app_database.dart';

void main() {
  late AppDatabase db;
  const now = 1797000000000;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('creates all six tables and their indexes', () async {
    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final names = tables.map((row) => row.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'academic_periods',
        'subjects',
        'class_blocks',
        'schedule_exceptions',
        'assessments',
        'reminders',
        'attendance_records',
        'focus_sessions',
        'period_breaks',
        'notes',
        'attachments',
        'study_groups',
        'study_group_members',
      ]),
    );

    final indexes = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    final indexNames = indexes.map((row) => row.read<String>('name')).toSet();
    expect(
      indexNames,
      containsAll([
        'idx_periods_one_active',
        'idx_subjects_period',
        'idx_class_blocks_weekday',
        'idx_exceptions_block_date',
        'idx_assessments_due',
        'idx_reminders_remind_at',
        'idx_study_groups_period',
        'idx_group_members_group',
      ]),
    );
  });

  test(
    'stores linked rows across every table with foreign keys enabled',
    () async {
      await db
          .into(db.academicPeriods)
          .insert(
            AcademicPeriodsCompanion.insert(
              id: 'p1',
              name: '2026-2027',
              startDate: '2026-08-24',
              endDate: '2027-06-30',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.subjects)
          .insert(
            SubjectsCompanion.insert(
              id: 's1',
              periodId: 'p1',
              name: 'Historia',
              color: 0xFF54B785,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.classBlocks)
          .insert(
            ClassBlocksCompanion.insert(
              id: 'b1',
              subjectId: 's1',
              weekday: 1,
              startMinute: 480,
              endMinute: 570,
              room: const Value('Aula 4'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.scheduleExceptions)
          .insert(
            ScheduleExceptionsCompanion.insert(
              id: 'e1',
              classBlockId: const Value('b1'),
              subjectId: 's1',
              kind: 'rescheduled',
              originalDate: const Value('2026-09-07'),
              newDate: const Value('2026-09-08'),
              newStartMinute: const Value(600),
              newEndMinute: const Value(690),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.assessments)
          .insert(
            AssessmentsCompanion.insert(
              id: 'a1',
              subjectId: 's1',
              kind: 'exam',
              title: 'Parcial 1',
              dueAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.reminders)
          .insert(
            RemindersCompanion.insert(
              id: 'r1',
              assessmentId: const Value('a1'),
              remindAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final blocks = await db.select(db.classBlocks).get();
      expect(blocks.single.startMinute, 480);
      expect(blocks.single.endMinute, 570);
      final reminders = await db.select(db.reminders).get();
      expect(reminders.single.status, 'scheduled');
      expect(reminders.single.subjectId, isNull);
    },
  );

  test('rejects orphan subjects and invalid schedule blocks', () async {
    await expectLater(
      db
          .into(db.subjects)
          .insert(
            SubjectsCompanion.insert(
              id: 'orphan',
              periodId: 'missing',
              name: 'Huérfana',
              color: 0xFF3662E3,
              createdAt: now,
              updatedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );

    await db
        .into(db.academicPeriods)
        .insert(
          AcademicPeriodsCompanion.insert(
            id: 'p1',
            name: '2026',
            startDate: '2026-01-01',
            endDate: '2026-12-31',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.subjects)
        .insert(
          SubjectsCompanion.insert(
            id: 's1',
            periodId: 'p1',
            name: 'Física',
            color: 0xFF4AA2E4,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await expectLater(
      db
          .into(db.classBlocks)
          .insert(
            ClassBlocksCompanion.insert(
              id: 'invalid-block',
              subjectId: 's1',
              weekday: 8,
              startMinute: 600,
              endMinute: 500,
              createdAt: now,
              updatedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('stores study groups and members with foreign keys', () async {
    await db
        .into(db.academicPeriods)
        .insert(
          AcademicPeriodsCompanion.insert(
            id: 'p1',
            name: '2026',
            startDate: '2026-01-01',
            endDate: '2026-12-31',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.studyGroups)
        .insert(
          StudyGroupsCompanion.insert(
            id: 'g1',
            periodId: 'p1',
            name: 'Equipo 3',
            color: 0xFF5481E6,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.studyGroupMembers)
        .insert(
          StudyGroupMembersCompanion.insert(
            id: 'm1',
            groupId: 'g1',
            name: 'Ana',
            createdAt: now,
            updatedAt: now,
          ),
        );
    final members = await db.select(db.studyGroupMembers).get();
    expect(members.single.name, 'Ana');

    await expectLater(
      db
          .into(db.studyGroupMembers)
          .insert(
            StudyGroupMembersCompanion.insert(
              id: 'orphan-member',
              groupId: 'missing',
              name: 'Luis',
              createdAt: now,
              updatedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db
          .into(db.studyGroups)
          .insert(
            StudyGroupsCompanion.insert(
              id: 'orphan-group',
              periodId: 'missing',
              name: 'Huérfano',
              color: 0xFF5481E6,
              createdAt: now,
              updatedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });
}
