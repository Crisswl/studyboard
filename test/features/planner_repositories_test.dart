import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/core/database/database_exceptions.dart';
import 'package:studyboard/features/assessments/data/assessment_repository_impl.dart';
import 'package:studyboard/features/assessments/domain/assessment.dart';
import 'package:studyboard/features/assessments/domain/assessment_repository.dart';
import 'package:studyboard/features/attendance/data/attendance_repository_impl.dart';
import 'package:studyboard/features/attendance/domain/attendance_record.dart';
import 'package:studyboard/features/breaks/data/break_repository_impl.dart';
import 'package:studyboard/features/breaks/domain/break_repository.dart';
import 'package:studyboard/features/breaks/domain/period_break.dart';
import 'package:studyboard/features/export/domain/ics_builder.dart';
import 'package:studyboard/features/focus/data/focus_repository_impl.dart';
import 'package:studyboard/features/grades/domain/grade_math.dart';
import 'package:studyboard/features/notes/data/note_repository_impl.dart';
import 'package:studyboard/features/notes/domain/note_repository.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/schedule/data/schedule_repository_impl.dart';
import 'package:studyboard/features/schedule/domain/schedule_repository.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';
import 'package:studyboard/features/subjects/domain/subject_repository.dart';

void main() {
  late AppDatabase db;
  late PeriodRepositoryImpl periods;
  late SubjectRepositoryImpl subjects;
  late ScheduleRepositoryImpl schedule;
  late AssessmentRepositoryImpl assessments;
  late AttendanceRepositoryImpl attendance;
  late FocusRepositoryImpl focus;
  late BreakRepositoryImpl breaks;
  late NoteRepositoryImpl notes;
  late String periodId;
  final now = DateTime(2026, 3, 10, 12);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    periods = PeriodRepositoryImpl(db.periodDao, now: () => now);
    subjects = SubjectRepositoryImpl(db, now: () => now);
    schedule = ScheduleRepositoryImpl(db, now: () => now);
    assessments = AssessmentRepositoryImpl(db, now: () => now);
    attendance = AttendanceRepositoryImpl(db, now: () => now);
    focus = FocusRepositoryImpl(db, now: () => now);
    breaks = BreakRepositoryImpl(db, now: () => now);
    notes = NoteRepositoryImpl(db, now: () => now);
    periodId = await periods.createPeriod(
      name: '2026',
      kind: AcademicPeriodKind.schoolYear,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      activate: true,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('subjects', () {
    test('create, validate duplicates, update, and soft delete', () async {
      final id = await subjects.createSubject(
        periodId: periodId,
        name: '  Cálculo  ',
        color: 0xFF5481E6,
        teacherName: '  Dra. Gómez  ',
      );
      var list = await subjects.watchForPeriod(periodId).first;
      expect(list, hasLength(1));
      expect(list.single.name, 'Cálculo');
      expect(list.single.teacherName, 'Dra. Gómez');
      expect(list.single.initials, 'CÁ');

      await expectLater(
        subjects.createSubject(
          periodId: periodId,
          name: 'cálculo',
          color: 0xFF4CC38A,
        ),
        throwsA(
          isA<SubjectValidationException>().having(
            (e) => e.error,
            'error',
            SubjectValidationError.duplicateName,
          ),
        ),
      );
      await expectLater(
        subjects.createSubject(
          periodId: periodId,
          name: '   ',
          color: 0xFF4CC38A,
        ),
        throwsA(
          isA<SubjectValidationException>().having(
            (e) => e.error,
            'error',
            SubjectValidationError.emptyName,
          ),
        ),
      );

      await subjects.updateSubject(
        id: id,
        name: 'Cálculo II',
        color: 0xFF4CC38A,
        teacherName: '',
      );
      list = await subjects.watchForPeriod(periodId).first;
      expect(list.single.name, 'Cálculo II');
      expect(list.single.teacherName, isNull);
      expect(list.single.color, 0xFF4CC38A);

      await subjects.deleteSubject(id);
      list = await subjects.watchForPeriod(periodId).first;
      expect(list, isEmpty);
      final raw = await db.select(db.subjects).get();
      expect(raw.single.deletedAt, isNotNull);
    });

    test(
      'blocks deletion while classes, items, or attendance reference it',
      () async {
        final id = await subjects.createSubject(
          periodId: periodId,
          name: 'Física',
          color: 0xFF4CC38A,
        );
        final blockId = await schedule.createBlock(
          subjectId: id,
          weekday: 1,
          startMinute: 480,
          endMinute: 570,
        );
        await expectLater(
          subjects.deleteSubject(id),
          throwsA(isA<SubjectInUseException>()),
        );
        await schedule.deleteBlock(blockId);

        final assessmentId = await assessments.createAssessment(
          subjectId: id,
          kind: AssessmentKind.task,
          title: 'Taller',
          dueAt: DateTime(2026, 3, 15, 23, 59),
          isAllDay: false,
          priority: AssessmentPriority.medium,
        );
        await expectLater(
          subjects.deleteSubject(id),
          throwsA(isA<SubjectInUseException>()),
        );
        await assessments.deleteAssessment(assessmentId);

        await attendance.mark(
          subjectId: id,
          date: DateTime(2026, 3, 10),
          status: AttendanceStatus.present,
        );
        await expectLater(
          subjects.deleteSubject(id),
          throwsA(isA<SubjectInUseException>()),
        );
        await attendance.clear(subjectId: id, date: DateTime(2026, 3, 10));

        await subjects.deleteSubject(id);
        expect(await subjects.watchForPeriod(periodId).first, isEmpty);
      },
    );
  });

  group('schedule', () {
    late String subjectId;
    late String secondPeriodId;

    setUp(() async {
      subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Historia',
        color: 0xFFE2A84B,
      );
      secondPeriodId = await periods.createPeriod(
        name: '2027',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 12, 31),
        activate: false,
      );
    });

    test(
      'creates blocks, trims rooms, and rejects overlaps and bad times',
      () async {
        final id = await schedule.createBlock(
          subjectId: subjectId,
          weekday: 1,
          startMinute: 480,
          endMinute: 570,
          room: '  Aula 204  ',
        );
        final list = await schedule.getForPeriod(periodId);
        expect(list.single.room, 'Aula 204');
        expect(list.single.durationMinutes, 90);

        await expectLater(
          schedule.createBlock(
            subjectId: subjectId,
            weekday: 1,
            startMinute: 540,
            endMinute: 600,
          ),
          throwsA(
            isA<ClassBlockValidationException>().having(
              (e) => e.error,
              'error',
              ClassBlockValidationError.overlap,
            ),
          ),
        );
        // Touching ranges do not overlap.
        final second = await schedule.createBlock(
          subjectId: subjectId,
          weekday: 1,
          startMinute: 570,
          endMinute: 600,
        );
        await expectLater(
          schedule.createBlock(
            subjectId: subjectId,
            weekday: 2,
            startMinute: 600,
            endMinute: 600,
          ),
          throwsA(
            isA<ClassBlockValidationException>().having(
              (e) => e.error,
              'error',
              ClassBlockValidationError.invalidTime,
            ),
          ),
        );
        await expectLater(
          schedule.createBlock(
            subjectId: subjectId,
            weekday: 8,
            startMinute: 600,
            endMinute: 660,
          ),
          throwsA(isA<ClassBlockValidationException>()),
        );
        await expectLater(
          schedule.createBlock(
            subjectId: 'missing',
            weekday: 2,
            startMinute: 600,
            endMinute: 660,
          ),
          throwsA(
            isA<ClassBlockValidationException>().having(
              (e) => e.error,
              'error',
              ClassBlockValidationError.subjectMissing,
            ),
          ),
        );

        await schedule.updateBlock(
          id: second,
          subjectId: subjectId,
          weekday: 1,
          startMinute: 600,
          endMinute: 660,
          room: 'Lab',
        );
        final updated = await schedule.getForPeriod(periodId);
        expect(updated.firstWhere((b) => b.id == second).room, 'Lab');

        await schedule.deleteBlock(id);
        await expectLater(
          schedule.deleteBlock(id),
          throwsA(isA<ClassBlockNotFoundException>()),
        );
      },
    );

    test('creates the same class on several weekdays atomically', () async {
      final ids = await schedule.createBlocks(
        subjectId: subjectId,
        weekdays: [3, 1, 3],
        startMinute: 480,
        endMinute: 570,
        room: '  Aula 12  ',
      );
      expect(ids, hasLength(2));
      final blocks = await schedule.getForPeriod(periodId);
      expect(blocks.map((b) => b.weekday).toList(), [1, 3]);
      expect(blocks.every((b) => b.room == 'Aula 12'), isTrue);
      expect(
        blocks.every((b) => b.startMinute == 480 && b.endMinute == 570),
        isTrue,
      );

      await expectLater(
        schedule.createBlocks(
          subjectId: subjectId,
          weekdays: [2, 1],
          startMinute: 500,
          endMinute: 560,
        ),
        throwsA(
          isA<ClassBlockValidationException>()
              .having(
                (e) => e.error,
                'error',
                ClassBlockValidationError.overlap,
              )
              .having((e) => e.conflictingWeekdays, 'conflictingWeekdays', [1]),
        ),
      );
      // The valid Tuesday in the same request must not be created either.
      final after = await schedule.getForPeriod(periodId);
      expect(after, hasLength(2));
      expect(after.map((b) => b.weekday), isNot(contains(2)));

      await expectLater(
        schedule.createBlocks(
          subjectId: subjectId,
          weekdays: const [],
          startMinute: 600,
          endMinute: 660,
        ),
        throwsA(
          isA<ClassBlockValidationException>().having(
            (e) => e.error,
            'error',
            ClassBlockValidationError.invalidTime,
          ),
        ),
      );
    });

    test('allows the same slot in a different academic period', () async {
      final otherSubject = await subjects.createSubject(
        periodId: secondPeriodId,
        name: 'Historia 2',
        color: 0xFFE2A84B,
      );
      await schedule.createBlock(
        subjectId: subjectId,
        weekday: 1,
        startMinute: 480,
        endMinute: 570,
      );
      await expectLater(
        schedule.createBlock(
          subjectId: otherSubject,
          weekday: 1,
          startMinute: 480,
          endMinute: 570,
        ),
        completes,
      );
    });
  });

  group('assessments', () {
    late String subjectId;

    setUp(() async {
      subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Biología',
        color: 0xFF4CC38A,
      );
    });

    test('creates items with reminders and updates them', () async {
      final due = DateTime(2026, 3, 20, 18);
      final id = await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.exam,
        title: '  Examen parcial  ',
        dueAt: due,
        isAllDay: false,
        priority: AssessmentPriority.high,
        description: 'Capítulos 1 a 4',
        score: 8.5,
        maxScore: 10,
        weight: 2,
        remindOffsetMinutes: -60,
      );

      final items = await assessments.getForPeriod(periodId);
      expect(items, hasLength(1));
      final item = items.single;
      expect(item.title, 'Examen parcial');
      expect(item.kind, AssessmentKind.exam);
      expect(item.priority, AssessmentPriority.high);
      expect(item.description, 'Capítulos 1 a 4');
      expect(item.percentage, closeTo(85, 0.001));
      expect(item.dueAt.toUtc(), due.toUtc());
      expect(item.isPending, isTrue);

      final reminders = await assessments
          .watchRemindersForPeriod(periodId)
          .first;
      expect(reminders, hasLength(1));
      expect(reminders.single.offsetMinutes, -60);
      expect(
        reminders.single.remindAt.toUtc(),
        due.toUtc().subtract(const Duration(hours: 1)),
      );

      final newDue = DateTime(2026, 3, 22, 9, 30);
      await assessments.updateAssessment(
        id: id,
        subjectId: subjectId,
        kind: AssessmentKind.task,
        title: 'Examen final',
        dueAt: newDue,
        isAllDay: false,
        priority: AssessmentPriority.low,
        score: null,
        maxScore: 20,
        weight: 3,
      );
      final updated = (await assessments.getForPeriod(periodId)).single;
      expect(updated.title, 'Examen final');
      expect(updated.score, isNull);
      expect(updated.maxScore, 20);
      expect(updated.weight, 3);
      expect(
        await assessments.watchRemindersForPeriod(periodId).first,
        isEmpty,
      );

      await assessments.setStatus(id, AssessmentStatus.done);
      final done = (await assessments.getForPeriod(periodId)).single;
      expect(done.isDone, isTrue);
      expect(done.completedAt, isNotNull);

      await assessments.deleteAssessment(id);
      expect(await assessments.getForPeriod(periodId), isEmpty);
      await expectLater(
        assessments.deleteAssessment(id),
        throwsA(isA<AssessmentNotFoundException>()),
      );
    });

    test('validates title and grade values', () async {
      Future<String> create({
        String title = 'Tarea',
        double? score,
        double maxScore = 100,
        double weight = 1,
      }) {
        return assessments.createAssessment(
          subjectId: subjectId,
          kind: AssessmentKind.task,
          title: title,
          dueAt: DateTime(2026, 3, 20),
          isAllDay: true,
          priority: AssessmentPriority.none,
          score: score,
          maxScore: maxScore,
          weight: weight,
        );
      }

      await expectLater(
        create(title: '  '),
        throwsA(
          isA<AssessmentValidationException>().having(
            (e) => e.error,
            'error',
            AssessmentValidationError.emptyTitle,
          ),
        ),
      );
      await expectLater(
        create(score: 5, maxScore: 0),
        throwsA(
          isA<AssessmentValidationException>().having(
            (e) => e.error,
            'error',
            AssessmentValidationError.invalidGrade,
          ),
        ),
      );
      await expectLater(
        create(score: 5, weight: 0),
        throwsA(isA<AssessmentValidationException>()),
      );
      await expectLater(
        create(title: 'x' * 161),
        throwsA(
          isA<AssessmentValidationException>().having(
            (e) => e.error,
            'error',
            AssessmentValidationError.titleTooLong,
          ),
        ),
      );
      await expectLater(
        assessments.createAssessment(
          subjectId: 'missing',
          kind: AssessmentKind.task,
          title: 'Tarea',
          dueAt: DateTime(2026, 3, 20),
          isAllDay: true,
          priority: AssessmentPriority.none,
        ),
        throwsA(
          isA<AssessmentValidationException>().having(
            (e) => e.error,
            'error',
            AssessmentValidationError.subjectMissing,
          ),
        ),
      );
    });

    test('anchors all-day reminders at 09:00 local time', () async {
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.exam,
        title: 'Entrega',
        dueAt: DateTime.utc(2026, 4, 10),
        isAllDay: true,
        priority: AssessmentPriority.medium,
        remindOffsetMinutes: -1440,
      );
      final reminder =
          (await assessments.watchRemindersForPeriod(periodId).first).single;
      expect(reminder.remindAt.toUtc(), DateTime(2026, 4, 9, 9).toUtc());
    });
  });

  group('attendance', () {
    test('marks, updates, and clears a subject-day record', () async {
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Química',
        color: 0xFFE77975,
      );
      await attendance.mark(
        subjectId: subjectId,
        date: DateTime(2026, 3, 10, 15),
        status: AttendanceStatus.present,
      );
      await attendance.mark(
        subjectId: subjectId,
        date: DateTime(2026, 3, 10),
        status: AttendanceStatus.late,
        note: 'Llegó 10 minutos tarde',
      );
      var records = await attendance.watchForPeriod(periodId).first;
      expect(records, hasLength(1));
      expect(records.single.status, AttendanceStatus.late);
      expect(records.single.countsAsPresent, isTrue);
      expect(records.single.date, DateTime(2026, 3, 10));
      expect(records.single.note, 'Llegó 10 minutos tarde');

      await attendance.mark(
        subjectId: subjectId,
        date: DateTime(2026, 3, 11),
        status: AttendanceStatus.absent,
      );
      records = await attendance.watchForPeriod(periodId).first;
      expect(records, hasLength(2));

      await attendance.clear(subjectId: subjectId, date: DateTime(2026, 3, 10));
      records = await attendance.watchForPeriod(periodId).first;
      expect(records, hasLength(1));
      expect(records.single.status, AttendanceStatus.absent);
      expect(records.single.countsAsPresent, isFalse);
    });
  });

  group('focus', () {
    test('records and maps completed sessions', () async {
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Arte',
        color: 0xFFF472B6,
      );
      final started = DateTime(2026, 3, 10, 9);
      final ended = DateTime(2026, 3, 10, 9, 25);
      await focus.recordSession(
        startedAt: started,
        endedAt: ended,
        durationSeconds: 1500,
        subjectId: subjectId,
      );
      await focus.recordSession(
        startedAt: DateTime(2026, 3, 10, 10),
        endedAt: DateTime(2026, 3, 10, 10, 5),
        durationSeconds: 300,
      );
      final sessions = await focus.watchAll().first;
      expect(sessions, hasLength(2));
      expect(sessions.last.subjectId, subjectId);
      expect(sessions.last.durationMinutes, 25);
      expect(sessions.last.startedAt, started);
      expect(sessions.last.endedAt, ended);
      expect(sessions.first.subjectId, isNull);
    });
  });

  group('breaks', () {
    test('creates, validates, updates, and deletes recess ranges', () async {
      final id = await breaks.createBreak(
        periodId: periodId,
        name: '  Semana Santa  ',
        startDate: DateTime(2026, 3, 30),
        endDate: DateTime(2026, 4, 3),
        note: '  Viaje  ',
      );
      var list = await breaks.watchForPeriod(periodId).first;
      expect(list, hasLength(1));
      expect(list.single.name, 'Semana Santa');
      expect(list.single.note, 'Viaje');
      expect(list.single.dayCount, 5);
      expect(list.single.contains(DateTime(2026, 3, 30, 18)), isTrue);
      expect(list.single.contains(DateTime(2026, 4, 4)), isFalse);
      expect(findBreakOn(list, DateTime(2026, 4, 1)), list.single);

      await expectLater(
        breaks.createBreak(
          periodId: periodId,
          name: '   ',
          startDate: DateTime(2026, 5, 1),
          endDate: DateTime(2026, 5, 1),
        ),
        throwsA(
          isA<BreakValidationException>().having(
            (e) => e.error,
            'error',
            BreakValidationError.emptyName,
          ),
        ),
      );
      await expectLater(
        breaks.createBreak(
          periodId: periodId,
          name: 'Invertido',
          startDate: DateTime(2026, 5, 2),
          endDate: DateTime(2026, 5, 1),
        ),
        throwsA(
          isA<BreakValidationException>().having(
            (e) => e.error,
            'error',
            BreakValidationError.invalidRange,
          ),
        ),
      );
      await expectLater(
        breaks.createBreak(
          periodId: periodId,
          name: 'x' * 121,
          startDate: DateTime(2026, 5, 1),
          endDate: DateTime(2026, 5, 1),
        ),
        throwsA(isA<BreakValidationException>()),
      );

      await breaks.updateBreak(
        id: id,
        name: 'Vacaciones',
        startDate: DateTime(2026, 3, 29),
        endDate: DateTime(2026, 4, 5),
        note: '',
      );
      list = await breaks.watchForPeriod(periodId).first;
      expect(list.single.name, 'Vacaciones');
      expect(list.single.note, isNull);
      expect(list.single.dayCount, 8);

      await breaks.deleteBreak(id);
      expect(await breaks.watchForPeriod(periodId).first, isEmpty);
      await expectLater(
        breaks.deleteBreak(id),
        throwsA(isA<BreakNotFoundException>()),
      );
    });
  });

  group('notes and attachments', () {
    test('creates, updates, validates, and soft-deletes notes', () async {
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Literatura',
        color: 0xFF9B7BF0,
      );
      final id = await notes.createNote(
        periodId: periodId,
        subjectId: subjectId,
        title: '  Modernismo  ',
        body: '  Apuntes de clase  ',
      );
      var list = await notes.watchForPeriod(periodId).first;
      expect(list, hasLength(1));
      expect(list.single.title, 'Modernismo');
      expect(list.single.body, 'Apuntes de clase');
      expect(list.single.subjectId, subjectId);

      await expectLater(
        notes.createNote(periodId: periodId, title: '   '),
        throwsA(
          isA<NoteValidationException>().having(
            (e) => e.error,
            'error',
            NoteValidationError.emptyTitle,
          ),
        ),
      );
      await expectLater(
        notes.createNote(periodId: periodId, title: 'x' * 161),
        throwsA(isA<NoteValidationException>()),
      );

      await notes.updateNote(
        id: id,
        subjectId: null,
        title: 'Romanticismo',
        body: '',
      );
      list = await notes.watchForPeriod(periodId).first;
      expect(list.single.title, 'Romanticismo');
      expect(list.single.subjectId, isNull);
      expect(list.single.body, isNull);

      await notes.deleteNote(id);
      expect(await notes.watchForPeriod(periodId).first, isEmpty);
      await expectLater(
        notes.deleteNote(id),
        throwsA(isA<NoteNotFoundException>()),
      );
    });

    test('stores attachment bytes, enforces limits, and removes them with the note', () async {
      final noteId = await notes.createNote(
        periodId: periodId,
        title: 'Fórmulas',
      );
      final attachmentId = await notes.addAttachment(
        noteId: noteId,
        fileName: '  formulas.pdf  ',
        mimeType: 'application/pdf',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
      );
      var attachments = await notes.watchAttachmentsForPeriod(periodId).first;
      expect(attachments, hasLength(1));
      expect(attachments.single.fileName, 'formulas.pdf');
      expect(attachments.single.mimeType, 'application/pdf');
      expect(attachments.single.sizeBytes, 4);
      expect(attachments.single.data, [1, 2, 3, 4]);

      await expectLater(
        notes.addAttachment(
          noteId: noteId,
          fileName: 'vacío.txt',
          bytes: Uint8List(0),
        ),
        throwsA(
          isA<AttachmentValidationException>().having(
            (e) => e.error,
            'error',
            AttachmentValidationError.emptyFile,
          ),
        ),
      );
      await expectLater(
        notes.addAttachment(
          noteId: noteId,
          fileName: 'grande.bin',
          bytes: Uint8List(NoteRepository.maxAttachmentBytes + 1),
        ),
        throwsA(
          isA<AttachmentValidationException>().having(
            (e) => e.error,
            'error',
            AttachmentValidationError.tooLarge,
          ),
        ),
      );
      await expectLater(
        notes.addAttachment(
          noteId: 'missing',
          fileName: 'a.txt',
          bytes: Uint8List.fromList([1]),
        ),
        throwsA(isA<NoteNotFoundException>()),
      );

      await notes.deleteAttachment(attachmentId);
      expect(await notes.watchAttachmentsForPeriod(periodId).first, isEmpty);
      await expectLater(
        notes.deleteAttachment(attachmentId),
        throwsA(isA<AttachmentNotFoundException>()),
      );

      final secondId = await notes.addAttachment(
        noteId: noteId,
        fileName: 'resumen.txt',
        bytes: Uint8List.fromList([9]),
      );
      expect(secondId, isNotEmpty);
      await notes.deleteNote(noteId);
      expect(await notes.watchAttachmentsForPeriod(periodId).first, isEmpty);
      final raw = await db.select(db.attachments).get();
      expect(raw.every((row) => row.deletedAt != null), isTrue);
    });
  });

  group('grade math', () {
    test('computes weighted subject averages and overall average', () async {
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Matemáticas',
        color: 0xFF5481E6,
      );
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.task,
        title: 'Taller',
        dueAt: DateTime(2026, 3, 1),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 80,
        maxScore: 100,
        weight: 1,
      );
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.exam,
        title: 'Parcial',
        dueAt: DateTime(2026, 3, 2),
        isAllDay: true,
        priority: AssessmentPriority.none,
        score: 9,
        maxScore: 10,
        weight: 2,
      );
      await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.task,
        title: 'Sin nota',
        dueAt: DateTime(2026, 3, 3),
        isAllDay: true,
        priority: AssessmentPriority.none,
      );
      final items = await assessments.getForPeriod(periodId);
      final average = weightedAverage(items);
      expect(average, closeTo(86.6667, 0.001));
      expect(overallAverage([average, null, 70]), closeTo(78.3333, 0.001));
      expect(weightedAverage(const []), isNull);
      expect(overallAverage(const [null, null]), isNull);
    });
  });

  group('ICS builder', () {
    test('emits classes, timed and all-day items, reminders, and folds lines', () async {
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Cálculo, avanzado; I',
        color: 0xFF5481E6,
      );
      final blockId = await schedule.createBlock(
        subjectId: subjectId,
        weekday: DateTime.monday,
        startMinute: 8 * 60,
        endMinute: 9 * 60 + 30,
        room: 'Aula 204',
      );
      final taskId = await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.task,
        title: 'Ensayo; final, parte 1\ncon notas',
        description: 'Línea uno\nLínea dos con un texto bastante largo para forzar el plegado de líneas del estándar iCalendar sin romper caracteres acentuados: áéíóú.',
        dueAt: DateTime(2026, 3, 10, 23, 59),
        isAllDay: false,
        priority: AssessmentPriority.high,
        remindOffsetMinutes: -1440,
      );
      final examId = await assessments.createAssessment(
        subjectId: subjectId,
        kind: AssessmentKind.exam,
        title: 'Examen final',
        dueAt: DateTime.utc(2026, 4, 10),
        isAllDay: true,
        priority: AssessmentPriority.high,
      );
      final period = (await periods.watchActive().first)!;
      final list = await subjects.watchForPeriod(periodId).first;
      final blocks = await schedule.getForPeriod(periodId);
      final items = await assessments.getForPeriod(periodId);
      final reminders = await assessments
          .watchRemindersForPeriod(periodId)
          .first;
      final breakId = await breaks.createBreak(
        periodId: periodId,
        name: 'Pausa',
        startDate: DateTime(2026, 1, 12),
        endDate: DateTime(2026, 1, 18),
      );
      final breakList = await breaks.watchForPeriod(periodId).first;
      expect(breakId, isNotEmpty);
      final ics = buildIcs(
        period: period,
        subjects: list,
        blocks: blocks,
        assessments: items,
        reminders: reminders,
        breaks: breakList,
        generatedAt: DateTime.utc(2026, 3, 1, 10),
      );

      expect(ics.endsWith('\r\n'), isTrue);
      final physicalLines = ics.split('\r\n');
      for (final line in physicalLines) {
        expect(utf8.encode(line).length, lessThanOrEqualTo(75));
      }
      final unfolded = ics.replaceAll('\r\n ', '');
      expect(unfolded, contains('BEGIN:VCALENDAR'));
      expect(unfolded, contains('VERSION:2.0'));
      expect(unfolded, contains('X-WR-CALNAME:2026'));
      expect(unfolded, contains('UID:$blockId@studyboard.local'));
      // 2026-01-05 is the first Monday on or after the term start.
      final start = DateTime(2026, 1, 5, 8).toUtc();
      final end = DateTime(2026, 1, 5, 9, 30).toUtc();
      expect(unfolded, contains('DTSTART:${_utc(start)}'));
      expect(unfolded, contains('DTEND:${_utc(end)}'));
      expect(
        unfolded,
        contains(
          'RRULE:FREQ=WEEKLY;BYDAY=MO;UNTIL=${_utc(DateTime(2026, 12, 31, 23, 59, 59).toUtc())}',
        ),
      );
      expect(unfolded, contains('SUMMARY:Cálculo\\, avanzado\\; I · Aula 204'));
      expect(unfolded, contains('LOCATION:Aula 204'));
      expect(
        unfolded,
        contains('EXDATE:${_utc(DateTime(2026, 1, 12, 8).toUtc())}'),
      );

      expect(unfolded, contains('UID:$taskId@studyboard.local'));
      expect(
        unfolded,
        contains('DTSTART:${_utc(DateTime(2026, 3, 10, 23, 59).toUtc())}'),
      );
      expect(
        unfolded,
        contains('SUMMARY:Ensayo\\; final\\, parte 1\\ncon notas'),
      );
      expect(unfolded, contains('DESCRIPTION:Línea uno\\nLínea dos'));
      expect(unfolded, contains('BEGIN:VALARM'));
      expect(unfolded, contains('TRIGGER:-P1D'));
      expect(unfolded, contains('END:VALARM'));

      expect(unfolded, contains('UID:$examId@studyboard.local'));
      expect(unfolded, contains('DTSTART;VALUE=DATE:20260410'));
      expect(unfolded, contains('DTEND;VALUE=DATE:20260411'));
      expect(unfolded, contains('SUMMARY:Examen final'));
    });

    test(
      'returns a valid empty calendar when there is nothing to export',
      () async {
        final period = (await periods.watchActive().first)!;
        final ics = buildIcs(
          period: period,
          subjects: const [],
          blocks: const [],
          assessments: const [],
          generatedAt: DateTime.utc(2026, 3, 1, 10),
        );
        expect(ics, contains('BEGIN:VCALENDAR\r\n'));
        expect(ics, contains('END:VCALENDAR\r\n'));
        expect(ics, isNot(contains('BEGIN:VEVENT')));
      },
    );
  });
}

String _utc(DateTime value) {
  final d = value.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}${two(d.month)}${two(d.day)}'
      'T${two(d.hour)}${two(d.minute)}${two(d.second)}Z';
}
