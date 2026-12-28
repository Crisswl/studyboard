import '../../schedule/domain/schedule_repository.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/domain/subject_repository.dart';
import '../../subjects/presentation/subject_palette.dart';
import '../domain/schedule_scan.dart';

class ImportScheduleResult {
  const ImportScheduleResult({
    required this.imported,
    required this.skipped,
    required this.subjectsCreated,
  });

  final int imported;
  final int skipped;
  final int subjectsCreated;
}

class _Interval {
  const _Interval(this.weekday, this.start, this.end);

  final int weekday;
  final int start;
  final int end;

  bool overlaps(int otherWeekday, int otherStart, int otherEnd) =>
      weekday == otherWeekday && start < otherEnd && end > otherStart;
}

/// Imports scanned classes into a period, reusing existing subjects by name
/// (case-insensitive) and creating missing ones with the next palette color.
/// Classes that overlap an existing or already-imported block are skipped
/// before any subject is created.
class ScheduleImporter {
  ScheduleImporter(this._subjects, this._schedule);

  final SubjectRepository _subjects;
  final ScheduleRepository _schedule;

  Future<ImportScheduleResult> importClasses({
    required String periodId,
    required List<ScannedClass> classes,
  }) async {
    final existing = await _subjects.getForPeriod(periodId);
    final byName = <String, Subject>{
      for (final subject in existing)
        subject.name.trim().toLowerCase(): subject,
    };
    final occupied = <_Interval>[
      for (final block in await _schedule.getForPeriod(periodId))
        _Interval(block.weekday, block.startMinute, block.endMinute),
    ];
    var colorIndex = existing.length;
    var imported = 0;
    var skipped = 0;
    var subjectsCreated = 0;

    for (final draft in classes) {
      if (!_isValidDraft(draft)) {
        skipped += 1;
        continue;
      }
      final overlaps = occupied.any(
        (interval) => interval.overlaps(
          draft.weekday,
          draft.startMinute,
          draft.endMinute,
        ),
      );
      if (overlaps) {
        skipped += 1;
        continue;
      }
      final key = draft.subjectName.trim().toLowerCase();
      var subject = byName[key];
      if (subject == null) {
        final color = subjectPalette[colorIndex % subjectPalette.length];
        colorIndex += 1;
        try {
          final id = await _subjects.createSubject(
            periodId: periodId,
            name: draft.subjectName,
            color: color,
            teacherName: draft.teacherName,
          );
          subject = Subject(
            id: id,
            periodId: periodId,
            name: draft.subjectName.trim(),
            color: color,
            sortOrder: 0,
            teacherName: draft.teacherName,
          );
          byName[key] = subject;
          subjectsCreated += 1;
        } catch (_) {
          skipped += 1;
          continue;
        }
      }
      try {
        await _schedule.createBlock(
          subjectId: subject.id,
          weekday: draft.weekday,
          startMinute: draft.startMinute,
          endMinute: draft.endMinute,
          room: draft.room,
        );
        occupied.add(
          _Interval(draft.weekday, draft.startMinute, draft.endMinute),
        );
        imported += 1;
      } catch (_) {
        skipped += 1;
      }
    }
    return ImportScheduleResult(
      imported: imported,
      skipped: skipped,
      subjectsCreated: subjectsCreated,
    );
  }

  bool _isValidDraft(ScannedClass draft) {
    if (draft.subjectName.trim().isEmpty) return false;
    if (draft.weekday < 1 || draft.weekday > 7) return false;
    if (draft.startMinute < 0 ||
        draft.startMinute > 1439 ||
        draft.endMinute < 1 ||
        draft.endMinute > 1440 ||
        draft.endMinute <= draft.startMinute) {
      return false;
    }
    return true;
  }
}
