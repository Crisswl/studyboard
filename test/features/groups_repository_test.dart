import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/core/database/database_exceptions.dart';
import 'package:studyboard/features/groups/data/study_group_repository_impl.dart';
import 'package:studyboard/features/groups/domain/study_group_repository.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

void main() {
  late AppDatabase db;
  late StudyGroupRepositoryImpl groups;
  late SubjectRepositoryImpl subjects;
  late String periodId;
  late String subjectId;
  var now = DateTime.utc(2026, 3, 10, 12);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final periods = PeriodRepositoryImpl(db.periodDao, now: () => now);
    subjects = SubjectRepositoryImpl(db, now: () => now);
    groups = StudyGroupRepositoryImpl(db, now: () => now);
    periodId = await periods.createPeriod(
      name: '2026',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      activate: true,
    );
    subjectId = await subjects.createSubject(
      periodId: periodId,
      name: 'Cálculo II',
      color: 0xFF5481E6,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('creates, updates, and lists groups with normalized fields', () async {
    final id = await groups.createGroup(
      periodId: periodId,
      subjectId: subjectId,
      name: '  Equipo 3  ',
      description: '  Repaso de integrales  ',
      meetingNote: '  Jueves 18:00 · Biblioteca ',
      color: 0xFF4CC38A,
    );

    var list = await groups.watchForPeriod(periodId).first;
    expect(list, hasLength(1));
    final group = list.single;
    expect(group.id, id);
    expect(group.name, 'Equipo 3');
    expect(group.initials, 'E3');
    expect(group.subjectId, subjectId);
    expect(group.description, 'Repaso de integrales');
    expect(group.meetingNote, 'Jueves 18:00 · Biblioteca');
    expect(group.members, isEmpty);

    now = now.add(const Duration(minutes: 5));
    await groups.updateGroup(
      id: id,
      subjectId: null,
      name: 'Equipo Integrador',
      description: '   ',
      meetingNote: '',
      color: 0xFFE58A4C,
    );
    list = await groups.watchForPeriod(periodId).first;
    expect(list.single.name, 'Equipo Integrador');
    expect(list.single.subjectId, isNull);
    expect(list.single.description, isNull);
    expect(list.single.meetingNote, isNull);
    expect(list.single.color, 0xFFE58A4C);
    expect(list.single.updatedAt.isAfter(group.updatedAt), isTrue);
  });

  test('validates names, duplicates, and missing subjects', () async {
    await expectLater(
      groups.createGroup(periodId: periodId, name: '   ', color: 0xFF4CC38A),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.emptyName,
        ),
      ),
    );
    await expectLater(
      groups.createGroup(periodId: periodId, name: 'x' * 81, color: 0xFF4CC38A),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.nameTooLong,
        ),
      ),
    );
    await expectLater(
      groups.createGroup(
        periodId: periodId,
        subjectId: 'missing',
        name: 'Equipo',
        color: 0xFF4CC38A,
      ),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.subjectMissing,
        ),
      ),
    );

    final id = await groups.createGroup(
      periodId: periodId,
      name: 'Equipo Alfa',
      color: 0xFF4CC38A,
    );
    await expectLater(
      groups.createGroup(
        periodId: periodId,
        name: '  equipo alfa ',
        color: 0xFF4CC38A,
      ),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.duplicateName,
        ),
      ),
    );

    final otherId = await groups.createGroup(
      periodId: periodId,
      name: 'Equipo Beta',
      color: 0xFF4CC38A,
    );
    await expectLater(
      groups.updateGroup(id: otherId, name: 'EQUIPO ALFA', color: 0xFF4CC38A),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.duplicateName,
        ),
      ),
    );
    await groups.updateGroup(id: id, name: 'Equipo Alfa', color: 0xFF4CC38A);
  });

  test('adds, lists, removes members, and cascades on group delete', () async {
    final groupId = await groups.createGroup(
      periodId: periodId,
      name: 'Laboratorio',
      color: 0xFF4CC38A,
    );
    await expectLater(
      groups.addMember(groupId: groupId, name: '  '),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.emptyMemberName,
        ),
      ),
    );
    await expectLater(
      groups.addMember(groupId: 'missing', name: 'Ana'),
      throwsA(isA<StudyGroupNotFoundException>()),
    );
    await expectLater(
      groups.addMember(groupId: groupId, name: 'x' * 81),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.memberNameTooLong,
        ),
      ),
    );
    await expectLater(
      groups.addMember(groupId: groupId, name: 'Ana', contact: 'x' * 121),
      throwsA(
        isA<StudyGroupValidationException>().having(
          (e) => e.error,
          'error',
          StudyGroupValidationError.memberContactTooLong,
        ),
      ),
    );

    final anaId = await groups.addMember(
      groupId: groupId,
      name: ' Ana ',
      contact: ' ana@example.com ',
    );
    final luisId = await groups.addMember(groupId: groupId, name: 'Luis');
    var list = await groups.watchForPeriod(periodId).first;
    expect(list.single.members.map((m) => m.name), ['Ana', 'Luis']);
    expect(list.single.members.first.contact, 'ana@example.com');
    expect(list.single.members.last.contact, isNull);

    await groups.removeMember(anaId);
    list = await groups.watchForPeriod(periodId).first;
    expect(list.single.members.map((m) => m.id), [luisId]);
    await expectLater(
      groups.removeMember(anaId),
      throwsA(isA<StudyGroupMemberNotFoundException>()),
    );

    await groups.deleteGroup(groupId);
    list = await groups.watchForPeriod(periodId).first;
    expect(list, isEmpty);
    final rawMembers = await db.select(db.studyGroupMembers).get();
    expect(rawMembers.every((m) => m.deletedAt != null), isTrue);
    await expectLater(
      groups.deleteGroup(groupId),
      throwsA(isA<StudyGroupNotFoundException>()),
    );
  });

  test('group queries are scoped to the period', () async {
    final periods = PeriodRepositoryImpl(db.periodDao, now: () => now);
    final otherPeriod = await periods.createPeriod(
      name: '2027',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2027, 1, 1),
      endDate: DateTime(2027, 12, 31),
      activate: false,
    );
    await groups.createGroup(
      periodId: periodId,
      name: 'Grupo A',
      color: 0xFF4CC38A,
    );
    await groups.createGroup(
      periodId: otherPeriod,
      name: 'Grupo B',
      color: 0xFF4CC38A,
    );
    final first = await groups.watchForPeriod(periodId).first;
    final second = await groups.watchForPeriod(otherPeriod).first;
    expect(first.map((g) => g.name), ['Grupo A']);
    expect(second.map((g) => g.name), ['Grupo B']);
  });

  test(
    'soft-deleted groups can be recreated and do not block new rows',
    () async {
      final id = await groups.createGroup(
        periodId: periodId,
        name: 'Temporal',
        color: 0xFF4CC38A,
      );
      await groups.deleteGroup(id);
      final again = await groups.createGroup(
        periodId: periodId,
        name: 'Temporal',
        color: 0xFF4CC38A,
      );
      expect(again, isNot(id));
      final rows = await (db.select(
        db.studyGroups,
      )..where((t) => t.periodId.equals(periodId))).get();
      expect(rows, hasLength(2));
      expect(rows.where((r) => r.deletedAt == null), hasLength(1));
    },
  );
}
