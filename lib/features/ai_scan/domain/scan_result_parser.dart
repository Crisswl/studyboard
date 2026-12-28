import 'dart:convert';

import 'schedule_scan.dart';

/// Upper bound of classes accepted from a single AI response, matching the
/// local PDF importer so a runaway reply cannot flood the schedule.
const int maxScannedClasses = 300;

/// Parses the JSON returned by the AI model into [ScannedClass] entries.
///
/// Accepts a bare array, an object with a `classes`/`schedule` array, or JSON
/// wrapped in Markdown code fences. Invalid individual entries are skipped and
/// at most [maxScannedClasses] entries are returned.
List<ScannedClass> parseScannedClasses(String content) {
  final json = _extractJson(content);
  if (json == null) return const [];
  final dynamic decoded;
  try {
    decoded = jsonDecode(json);
  } catch (_) {
    return const [];
  }
  final list = _extractList(decoded);
  if (list == null) return const [];
  final result = <ScannedClass>[];
  for (final item in list) {
    if (result.length >= maxScannedClasses) break;
    if (item is! Map) continue;
    final parsed = _parseItem(Map<String, dynamic>.from(item));
    if (parsed != null) result.add(parsed);
  }
  return result;
}

String? _extractJson(String content) {
  var text = content.trim();
  if (text.isEmpty) return null;
  final fence = RegExp(
    r'```(?:json)?\s*([\s\S]*?)```',
    caseSensitive: false,
  ).firstMatch(text);
  if (fence != null) text = fence.group(1)!.trim();
  if (text.startsWith('{') || text.startsWith('[')) return text;
  final firstObj = text.indexOf('{');
  final firstArr = text.indexOf('[');
  int start;
  if (firstObj == -1) {
    start = firstArr;
  } else if (firstArr == -1) {
    start = firstObj;
  } else {
    start = firstObj < firstArr ? firstObj : firstArr;
  }
  if (start == -1) return null;
  final endChar = text[start] == '{' ? '}' : ']';
  final end = text.lastIndexOf(endChar);
  if (end <= start) return null;
  return text.substring(start, end + 1);
}

List<dynamic>? _extractList(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map) {
    for (final key in const ['classes', 'schedule', 'clases', 'items']) {
      final value = decoded[key];
      if (value is List) return value;
    }
  }
  return null;
}

ScannedClass? _parseItem(Map<String, dynamic> item) {
  final subject = _firstString(item, const [
    'subject',
    'subjectName',
    'subject_name',
    'course',
    'name',
    'materia',
  ]);
  if (subject == null) return null;
  final weekday = _parseWeekday(
    item['weekday'] ?? item['day'] ?? item['dia'] ?? item['día'],
  );
  final start = _parseTime(
    item['start'] ?? item['start_time'] ?? item['startTime'] ?? item['inicio'],
  );
  final end = _parseTime(
    item['end'] ?? item['end_time'] ?? item['endTime'] ?? item['fin'],
  );
  if (weekday == null || start == null || end == null || end <= start) {
    return null;
  }
  final room = _firstString(item, const [
    'room',
    'classroom',
    'location',
    'aula',
    'salon',
    'salón',
  ]);
  final teacher = _firstString(item, const [
    'teacher',
    'teacherName',
    'teacher_name',
    'professor',
    'profesor',
  ]);
  return ScannedClass(
    subjectName: subject.length > 120 ? subject.substring(0, 120) : subject,
    weekday: weekday,
    startMinute: start,
    endMinute: end,
    room: room == null
        ? null
        : (room.length > 80 ? room.substring(0, 80) : room),
    teacherName: teacher == null
        ? null
        : (teacher.length > 120 ? teacher.substring(0, 120) : teacher),
  );
}

String? _firstString(Map<String, dynamic> item, List<String> keys) {
  for (final key in keys) {
    final value = item[key];
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
  }
  return null;
}

int? _parseWeekday(Object? value) {
  if (value is int) return (value >= 1 && value <= 7) ? value : null;
  if (value is num) return _parseWeekday(value.toInt());
  if (value is! String) return null;
  final normalized = _normalize(value);
  final asInt = int.tryParse(normalized);
  if (asInt != null) return (asInt >= 1 && asInt <= 7) ? asInt : null;
  return switch (normalized) {
    '1' || 'lunes' || 'lun' || 'monday' || 'mon' || 'mo' => 1,
    '2' || 'martes' || 'mar' || 'tuesday' || 'tue' || 'tu' => 2,
    '3' || 'miercoles' || 'mie' || 'wednesday' || 'wed' || 'we' => 3,
    '4' || 'jueves' || 'jue' || 'thursday' || 'thu' || 'th' => 4,
    '5' || 'viernes' || 'vie' || 'friday' || 'fri' || 'fr' => 5,
    '6' || 'sabado' || 'sab' || 'saturday' || 'sat' || 'sa' => 6,
    '7' || 'domingo' || 'dom' || 'sunday' || 'sun' || 'su' => 7,
    _ => null,
  };
}

int? _parseTime(Object? value) {
  if (value is int) {
    if (value >= 0 && value <= 1439) return value;
    return null;
  }
  if (value is! String) return null;
  final raw = value.trim().toLowerCase();
  final match = RegExp(
    r'^(\d{1,2})(?::|\.|\s)?(\d{0,2})?\s*(am|pm|a\.m\.|p\.m\.)?$',
  ).firstMatch(raw);
  if (match == null) return null;
  var hour = int.parse(match.group(1)!);
  final minutePart = match.group(2);
  var minute = 0;
  if (minutePart != null && minutePart.isNotEmpty) {
    minute = int.parse(minutePart);
  }
  final meridiem = match.group(3);
  if (meridiem != null) {
    if (hour < 1 || hour > 12) return null;
    final isPm = meridiem.startsWith('p');
    if (isPm && hour < 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
  }
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return hour * 60 + minute;
}

String _normalize(String value) {
  const replacements = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'ñ': 'n',
    'ç': 'c',
  };
  final buffer = StringBuffer();
  for (final char in value.trim().toLowerCase().split('')) {
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
