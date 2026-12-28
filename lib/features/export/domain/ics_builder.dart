import '../../assessments/domain/assessment.dart';
import '../../breaks/domain/period_break.dart';
import '../../periods/domain/academic_period.dart';
import '../../schedule/domain/class_block.dart';
import '../../subjects/domain/subject.dart';

const _weekdayCodes = <int, String>{
  DateTime.monday: 'MO',
  DateTime.tuesday: 'TU',
  DateTime.wednesday: 'WE',
  DateTime.thursday: 'TH',
  DateTime.friday: 'FR',
  DateTime.saturday: 'SA',
  DateTime.sunday: 'SU',
};

/// Builds a standards-compliant iCalendar (RFC 5545) document with the
/// weekly class blocks, tasks/exams, and their reminders for [period].
String buildIcs({
  required AcademicPeriod period,
  required List<Subject> subjects,
  required List<ClassBlock> blocks,
  required List<Assessment> assessments,
  List<AssessmentReminder> reminders = const [],
  List<PeriodBreak> breaks = const [],
  DateTime? generatedAt,
}) {
  final stamp = _formatUtc((generatedAt ?? DateTime.now()).toUtc());
  final subjectById = {for (final subject in subjects) subject.id: subject};
  final reminderByAssessment = <String, AssessmentReminder>{};
  for (final reminder in reminders) {
    reminderByAssessment.putIfAbsent(reminder.assessmentId, () => reminder);
  }

  final lines = <String>[
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//StudyBoard//StudyBoard 0.2//EN',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'X-WR-CALNAME:${_escapeText(period.name)}',
  ];

  for (final block in blocks) {
    final subject = subjectById[block.subjectId];
    if (subject == null) continue;
    final window = _blockWindow(period, block);
    if (window == null) continue;
    final (start, end) = window;
    final dayOffset = (block.weekday - start.weekday + 7) % 7;
    final first = DateTime(start.year, start.month, start.day + dayOffset);
    if (first.isAfter(end)) continue;
    final startLocal = DateTime(
      first.year,
      first.month,
      first.day,
    ).add(Duration(minutes: block.startMinute));
    final endLocal = DateTime(
      first.year,
      first.month,
      first.day,
    ).add(Duration(minutes: block.endMinute));
    final untilLocal = DateTime(end.year, end.month, end.day, 23, 59, 59);
    final summary = block.room == null
        ? subject.name
        : '${subject.name} · ${block.room}';
    final excluded = <String>[];
    if (breaks.isNotEmpty) {
      for (
        var day = first;
        !day.isAfter(end);
        day = DateTime(day.year, day.month, day.day + 7)
      ) {
        final occursOnBreak = breaks.any(
          (item) => !day.isBefore(item.startDate) && !day.isAfter(item.endDate),
        );
        if (occursOnBreak) {
          excluded.add(
            _formatUtc(
              DateTime(
                day.year,
                day.month,
                day.day,
                startLocal.hour,
                startLocal.minute,
              ).toUtc(),
            ),
          );
        }
      }
    }

    lines.addAll([
      'BEGIN:VEVENT',
      'UID:${block.id}@studyboard.local',
      'DTSTAMP:$stamp',
      'DTSTART:${_formatUtc(startLocal.toUtc())}',
      'DTEND:${_formatUtc(endLocal.toUtc())}',
      'RRULE:FREQ=WEEKLY;BYDAY=${_weekdayCodes[block.weekday]};'
          'UNTIL=${_formatUtc(untilLocal.toUtc())}',
      if (excluded.isNotEmpty) 'EXDATE:${excluded.join(',')}',
      'SUMMARY:${_escapeText(summary)}',
      if (block.room != null) 'LOCATION:${_escapeText(block.room!)}',
      'CATEGORIES:${_escapeText(subject.name)}',
      'END:VEVENT',
    ]);
  }

  for (final item in assessments) {
    final subject = subjectById[item.subjectId];
    lines.addAll([
      'BEGIN:VEVENT',
      'UID:${item.id}@studyboard.local',
      'DTSTAMP:${_formatUtc(item.updatedAt.toUtc())}',
      if (item.isAllDay) ...[
        'DTSTART;VALUE=DATE:${_formatDate(item.localDate)}',
        'DTEND;VALUE=DATE:${_formatDate(item.localDate.add(const Duration(days: 1)))}',
      ] else ...[
        'DTSTART:${_formatUtc(item.dueAt.toUtc())}',
        'DTEND:${_formatUtc(item.dueAt.toUtc().add(const Duration(hours: 1)))}',
      ],
      'SUMMARY:${_escapeText(item.title)}',
      if (item.description != null)
        'DESCRIPTION:${_escapeText(item.description!)}',
      if (subject != null) 'CATEGORIES:${_escapeText(subject.name)}',
      'STATUS:${item.status == AssessmentStatus.cancelled ? 'CANCELLED' : 'CONFIRMED'}',
      if (item.isDone) 'X-STUDYBOARD-STATUS:DONE',
    ]);
    final reminder = reminderByAssessment[item.id];
    if (reminder != null && reminder.offsetMinutes != null) {
      final minutes = reminder.offsetMinutes!.abs();
      final trigger = minutes % 1440 == 0
          ? '-P${minutes ~/ 1440}D'
          : minutes % 60 == 0
          ? '-PT${minutes ~/ 60}H'
          : '-PT${minutes}M';
      lines.addAll([
        'BEGIN:VALARM',
        'ACTION:DISPLAY',
        'TRIGGER:$trigger',
        'DESCRIPTION:${_escapeText(reminder.title.isEmpty ? item.title : reminder.title)}',
        'END:VALARM',
      ]);
    }
    lines.add('END:VEVENT');
  }

  lines.add('END:VCALENDAR');
  return '${lines.map(_foldLine).join('\r\n')}\r\n';
}

(DateTime, DateTime)? _blockWindow(AcademicPeriod period, ClassBlock block) {
  var start = period.startDate;
  var end = period.endDate;
  if (block.effectiveFrom != null && block.effectiveFrom!.isAfter(start)) {
    start = block.effectiveFrom!;
  }
  if (block.effectiveUntil != null && block.effectiveUntil!.isBefore(end)) {
    end = block.effectiveUntil!;
  }
  if (start.isAfter(end)) return null;
  return (start, end);
}

String _two(int value) => value.toString().padLeft(2, '0');

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}${_two(date.month)}${_two(date.day)}';

String _formatUtc(DateTime date) {
  final utc = date.toUtc();
  return '${_formatDate(utc)}T${_two(utc.hour)}${_two(utc.minute)}'
      '${_two(utc.second)}Z';
}

String _escapeText(String value) {
  return value
      .replaceAll('\\', '\\\\')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,')
      .replaceAll('\r\n', '\\n')
      .replaceAll('\n', '\\n')
      .replaceAll('\r', '\\n');
}

/// Folds a content line so no physical line exceeds 75 UTF-8 octets.
String _foldLine(String line) {
  final buffer = StringBuffer();
  var octets = 0;
  var limit = 75;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = _utf8Length(rune);
    if (octets + size > limit) {
      buffer.write('\r\n ');
      octets = 1;
      limit = 75;
    }
    buffer.write(char);
    octets += size;
  }
  return buffer.toString();
}

int _utf8Length(int rune) {
  if (rune <= 0x7f) return 1;
  if (rune <= 0x7ff) return 2;
  if (rune <= 0xffff) return 3;
  return 4;
}
