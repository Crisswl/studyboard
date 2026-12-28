import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/period_dao.dart';
import 'tables/academic_periods.dart';
import 'tables/assessments.dart';
import 'tables/attachments.dart';
import 'tables/attendance_records.dart';
import 'tables/class_blocks.dart';
import 'tables/focus_sessions.dart';
import 'tables/notes.dart';
import 'tables/period_breaks.dart';
import 'tables/reminders.dart';
import 'tables/schedule_exceptions.dart';
import 'tables/study_group_members.dart';
import 'tables/study_groups.dart';
import 'tables/subjects.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AcademicPeriods,
    Subjects,
    ClassBlocks,
    ScheduleExceptions,
    Assessments,
    Reminders,
    AttendanceRecords,
    FocusSessions,
    PeriodBreaks,
    Notes,
    Attachments,
    StudyGroups,
    StudyGroupMembers,
  ],
  daos: [PeriodDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory or custom executor constructor for tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(assessments, assessments.score);
        await m.addColumn(assessments, assessments.maxScore);
        await m.addColumn(assessments, assessments.weight);
        await m.createTable(attendanceRecords);
        await m.createTable(focusSessions);
      }
      if (from < 3) {
        await m.createTable(periodBreaks);
        await m.createTable(notes);
        await m.createTable(attachments);
      }
      if (from < 4) {
        await m.createTable(studyGroups);
        await m.createTable(studyGroupMembers);
      }
      await _createIndexes();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexes() async {
    // At most one active period, even under concurrent writes.
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_periods_one_active '
      'ON academic_periods (is_active) '
      'WHERE is_active = 1 AND deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_subjects_period '
      'ON subjects (period_id, sort_order) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_class_blocks_subject '
      'ON class_blocks (subject_id) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_class_blocks_weekday '
      'ON class_blocks (weekday, start_minute) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_exceptions_block_date '
      'ON schedule_exceptions (class_block_id, original_date) '
      'WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_exceptions_new_date '
      'ON schedule_exceptions (new_date) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_assessments_due '
      'ON assessments (due_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_assessments_subject_due '
      'ON assessments (subject_id, due_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_assessments_status_due '
      'ON assessments (status, due_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminders_remind_at '
      'ON reminders (remind_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminders_assessment '
      'ON reminders (assessment_id) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminders_status_remind '
      'ON reminders (status, remind_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_attendance_subject_date '
      'ON attendance_records (subject_id, date) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_focus_started '
      'ON focus_sessions (started_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_breaks_period '
      'ON period_breaks (period_id, start_date) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_period '
      'ON notes (period_id, updated_at) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_attachments_note '
      'ON attachments (note_id) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_study_groups_period '
      'ON study_groups (period_id, name) WHERE deleted_at IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_group_members_group '
      'ON study_group_members (group_id) WHERE deleted_at IS NULL',
    );
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'studyboard',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
