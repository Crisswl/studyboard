import 'dart:math' as math;

import '../../ai_scan/domain/schedule_scan.dart';
import 'schedule_pdf_layout.dart';

/// Upper bound for imported drafts so a whole faculty catalog cannot freeze the
/// preview. Personal timetables are far below this limit.
const int maxParsedScheduleClasses = 300;

/// A parsed class plus the section/group it belongs to, when the PDF lists
/// several sections (for example a faculty timetable by section).
class ParsedScheduleClass {
  const ParsedScheduleClass({required this.draft, this.section});

  final ScannedClass draft;
  final String? section;
}

/// Result of reading a timetable PDF.
class ParsedSchedule {
  const ParsedSchedule({required this.classes, this.sections = const []});

  final List<ParsedScheduleClass> classes;

  /// Distinct section labels in document order (empty when not applicable).
  final List<String> sections;
}

/// Extracts classes from the positioned text runs of one or more PDF pages.
///
/// It understands several common timetable layouts:
/// - line lists such as `Lunes 07:00-09:00 Matemáticas Aula 3` (Spanish and
///   English day names, abbreviations, or BUAP day codes such as `L`, `AV`,
///   `X`, `Y`, `XX`, `YY`);
/// - BUAP academic programming rows (`CLAVE MATERIA NRC CUPO DÍAS HORARIO
///   UBICACIÓN DOCENTE`);
/// - day-column tables where time ranges sit under Lunes…Viernes headers;
/// - timetable grids where each row is a time slot and cells sit under day
///   headers.
ParsedSchedule parseSchedulePdf(List<ScheduleTextPage> pages) {
  final parser = _ScheduleParser();
  for (final page in pages) {
    parser._addPage(page);
  }
  return parser._finish();
}

// ---------------------------------------------------------------------------
// Regular expressions and lookup tables
// ---------------------------------------------------------------------------

/// A time range like `07:00-09:00`, `0700-0959`, `7:00 a 9:00` or `7h-9h`.
/// Groups 1-4 describe the start (h, m, compact, bare hour) and 5-8 the end.
final RegExp _timeRangePattern = RegExp(
  r'(?<![\d:])'
  r'(?:(\d{1,2})[:.](\d{2})|(\d{3,4})|(\d{1,2})\s*h(?:rs|oras?)?\.?)'
  r'\s*(?:[-–—]|\ba\b|\bto\b)\s*'
  r'(?:(\d{1,2})[:.](\d{2})|(\d{3,4})|(\d{1,2})\s*h(?:rs|oras?)?\.?)'
  r'(?:(?![\d:])|(?=\d[A-Za-z]))',
  caseSensitive: false,
);

const String _dayNameSource =
    r'lunes|martes|mi[eé]rcoles|jueves|viernes|s[aá]bado|domingo|'
    r'lun|mar|mi[eé]|jue|vie|s[aá]b|dom|'
    r'monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
    r'mon|tues?|wed|thurs?|fri|sat|sun';

const String _dayConnectorSource = r'[,/&]|-|\by\b|\be\b|\band\b|\ba\b';

final RegExp _dayNameSuffixPattern = RegExp(
  '(?<![A-Za-zÁÉÍÓÚÜÑáéíóúüñ])'
  '(?:(?:$_dayNameSource)\\.?)'
  '(?:\\s*(?:$_dayConnectorSource)\\s*(?:(?:$_dayNameSource)\\.?))*'
  r'\s*$',
  caseSensitive: false,
  unicode: true,
);

final RegExp _dayNamePrefixPattern = RegExp(
  '^\\s*'
  '(?:(?:$_dayNameSource)\\.?)'
  '(?:\\s*(?:$_dayConnectorSource)\\s*(?:(?:$_dayNameSource)\\.?))*',
  caseSensitive: false,
  unicode: true,
);

final RegExp _dayNameAnyPattern = RegExp(
  '(?<![A-Za-zÁÉÍÓÚÜÑáéíóúüñ])(?:$_dayNameSource)(?![A-Za-zÁÉÍÓÚÜÑáéíóúüñ])',
  caseSensitive: false,
  unicode: true,
);

/// BUAP day codes. Case-sensitive so ordinary words never match.
final RegExp _dayCodeSuffixPattern = RegExp(
  r'(?<![A-Za-z0-9])(?:(?:XX|YY|[LAMJVS])(?:\s*[,/&]\s*(?:XX|YY|[LAMJVS]))*|[LAMJVS]{1,6})\s*$',
);

final RegExp _dayCodePrefixPattern = RegExp(
  r'^\s*(?:(?:XX|YY|[LAMJVS])(?:\s*[,/&]\s*(?:XX|YY|[LAMJVS]))*|[LAMJVS]{1,6})(?![A-Za-z0-9])',
);

const Map<String, int> _dayNameMap = {
  'lunes': 1,
  'lun': 1,
  'monday': 1,
  'mon': 1,
  'martes': 2,
  'mar': 2,
  'tuesday': 2,
  'tue': 2,
  'tues': 2,
  'miercoles': 3,
  'mie': 3,
  'wednesday': 3,
  'wed': 3,
  'jueves': 4,
  'jue': 4,
  'thursday': 4,
  'thu': 4,
  'thur': 4,
  'thurs': 4,
  'viernes': 5,
  'vie': 5,
  'friday': 5,
  'fri': 5,
  'sabado': 6,
  'sab': 6,
  'saturday': 6,
  'sat': 6,
  'domingo': 7,
  'dom': 7,
  'sunday': 7,
  'sun': 7,
};

const Map<String, int> _headerDayMap = {
  ..._dayNameMap,
  'lu': 1,
  'mo': 1,
  'ma': 2,
  'tu': 2,
  'mi': 3,
  'we': 3,
  'ju': 4,
  'th': 4,
  'vi': 5,
  'fr': 5,
  'sa': 6,
  'su': 7,
  'do': 7,
  // BUAP single-letter codes.
  'l': 1,
  'a': 2,
  'm': 3,
  'j': 4,
  'v': 5,
  's': 6,
};

const Map<String, int> _dayCodeMap = {
  'l': 1,
  'a': 2,
  'm': 3,
  'j': 4,
  'v': 5,
  's': 6,
};

const Map<String, List<int>> _buapSpecialCodes = {
  'x': [1, 3, 4], // Lunes, miércoles y jueves
  'y': [2, 4, 5], // Martes, jueves y viernes
  'xx': [1, 3], // Lunes y miércoles
  'yy': [2, 5], // Martes y viernes
};

final RegExp _sectionPattern = RegExp(
  r'(?:secci[oó]n|seccion|section|grupo|group)\s*[#.:\-]?\s*([A-Za-z0-9\-]+)',
  caseSensitive: false,
);

final RegExp _separatorOnly = RegExp(r'^[\-–—|•·,;:]+$');
final RegExp _digitsOnly = RegExp(r'^\d{1,6}$');
final RegExp _courseCode = RegExp(r'^[A-Z]{2,6}\d{2,4}[A-Z]?$');
final RegExp _upperLetters = RegExp(r'^[A-Z]{2,6}$');
final RegExp _observationCode = RegExp(r'^[A-Z]{2,5}\d{2,4}[A-Z]{2,3}$');
final RegExp _compositeRoom = RegExp(
  r'^(?=[A-Za-z0-9./-]*\d)(?=[A-Za-z0-9./-]*[A-Za-z])[A-Za-z0-9]{1,6}[/-][A-Za-z0-9]{1,6}$',
);
final RegExp _shortRoom = RegExp(r'^[A-Za-z]{1,2}\d{2,4}[A-Za-z]?$');
final RegExp _gluedRoom = RegExp(
  r'^(?:aula|salon|sal[oó]n|lab|edif|edificio|modulo|m[oó]dulo)[-_]?\d+[A-Za-z]?$',
  caseSensitive: false,
);
final RegExp _digitalRoom = RegExp(r'^\d[A-Za-z]{1,3}\d[A-Za-z]?$');
final RegExp _roomWord = RegExp(
  r'^(?:aula|salon|lab|laboratorio|edif|edificio|modulo|bloque|room|classroom)$',
);
final RegExp _roomTokenInText = RegExp(
  r'[A-Za-z]{1,4}\s?\d{1,3}\s?[A-Za-z]?\s?[/-]\s?\d{1,6}(?!\d)'
  r'|\d[A-Za-z]{1,4}\s?\d?\s?[/-]\s?\d{1,6}(?!\d)'
  r'|\b\d[A-Za-z]{1,3}\d[A-Za-z]\b'
  r'|\b[A-Za-z]{1,2}\d{2,4}\b',
);

const Set<String> _junkSubjects = {
  'materia',
  'asignatura',
  'asignaturas',
  'horario',
  'horarios',
  'hora',
  'horas',
  'total',
  'total creditos',
  'observaciones',
  'profesor',
  'docente',
  'salon',
  'aula',
  'grupo',
  'seccion',
  'periodo',
  'fecha',
  'clave de dias',
  'clave',
  'dias',
  'dia',
  'subject',
  'course',
  'time',
  'day',
  'days',
  'room',
  'teacher',
  'section',
};

// ---------------------------------------------------------------------------
// Layout reconstruction
// ---------------------------------------------------------------------------

class _Cell {
  const _Cell({
    required this.text,
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
  });

  final String text;
  final double left;
  final double right;
  final double top;
  final double bottom;

  double get centerX => (left + right) / 2;
}

class _Line {
  const _Line({
    required this.cells,
    required this.runs,
    required this.centerY,
    required this.height,
  });

  final List<_Cell> cells;
  final List<ScheduleTextRun> runs;
  final double centerY;
  final double height;

  String get text => cells.map((cell) => cell.text).join(' ');
}

class _LineGroup {
  _LineGroup(ScheduleTextRun first)
    : runs = [first],
      centerY = first.centerY,
      height = first.height;

  final List<ScheduleTextRun> runs;
  final double centerY;
  double height;

  void add(ScheduleTextRun run) {
    runs.add(run);
    height = math.max(height, run.height);
  }
}

List<_Line> _buildLines(List<ScheduleTextRun> rawRuns) {
  final runs = <ScheduleTextRun>[];
  for (final run in rawRuns) {
    if (run.text.trim().isEmpty) continue;
    if (run.height.abs() < 0.05) continue;
    if ((run.right - run.left).abs() < 0.01) continue;
    runs.add(run);
  }
  if (runs.isEmpty) return const [];
  runs.sort((a, b) {
    final byY = b.centerY.compareTo(a.centerY);
    if (byY != 0) return byY;
    return a.left.compareTo(b.left);
  });

  final groups = <_LineGroup>[];
  for (final run in runs) {
    _LineGroup? target;
    for (var i = groups.length - 1; i >= 0 && i >= groups.length - 4; i--) {
      final group = groups[i];
      final tolerance = 0.75 * math.max(group.height, run.height);
      if ((group.centerY - run.centerY).abs() <= tolerance) {
        target = group;
        break;
      }
    }
    if (target == null) {
      groups.add(_LineGroup(run));
    } else {
      target.add(run);
    }
  }

  final lines = <_Line>[];
  for (final group in groups) {
    final cells = _mergeCells(group.runs);
    if (cells.isEmpty) continue;
    lines.add(
      _Line(
        cells: cells,
        runs: group.runs,
        centerY: group.centerY,
        height: group.height,
      ),
    );
  }
  return lines;
}

List<_Cell> _mergeCells(List<ScheduleTextRun> input) {
  final runs = [...input]..sort((a, b) => a.left.compareTo(b.left));
  final heights = runs.map((run) => run.height).toList()..sort();
  final rowHeight = math.max(heights[heights.length ~/ 2], 1.0);
  final wordGap = math.max(rowHeight * 0.09, 0.35);
  final cellGap = rowHeight * 0.3;

  final cells = <_Cell>[];
  final current = <ScheduleTextRun>[];
  var cellRight = double.negativeInfinity;

  void flush() {
    if (current.isEmpty) return;
    final buffer = StringBuffer();
    var left = current.first.left;
    var right = current.first.right;
    var top = current.first.top;
    var bottom = current.first.bottom;
    for (final run in current) {
      if (buffer.isNotEmpty) {
        final gap = run.left - right;
        final text = buffer.toString();
        if (gap > wordGap && !text.endsWith(' ') && !run.text.startsWith(' ')) {
          buffer.write(' ');
        }
      }
      buffer.write(run.text);
      left = math.min(left, run.left);
      right = math.max(right, run.right);
      top = math.max(top, run.top);
      bottom = math.min(bottom, run.bottom);
    }
    final text = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isNotEmpty) {
      cells.add(
        _Cell(text: text, left: left, right: right, top: top, bottom: bottom),
      );
    }
  }

  for (final run in runs) {
    if (current.isNotEmpty && run.left - cellRight > cellGap) {
      flush();
      current.clear();
      cellRight = double.negativeInfinity;
    }
    current.add(run);
    cellRight = math.max(cellRight, run.right);
  }
  flush();
  return cells;
}

// ---------------------------------------------------------------------------
// Table headers and column bands
// ---------------------------------------------------------------------------

enum _Role { day, time, subject, room, teacher, ignore, other }

class _Band {
  const _Band({
    required this.left,
    required this.right,
    required this.role,
    this.weekday,
  });

  final double left;
  final double right;
  final _Role role;
  final int? weekday;

  bool contains(double x) => x >= left && x <= right;
}

class _TableHeader {
  const _TableHeader({
    required this.lineIndex,
    required this.centerY,
    required this.height,
    required this.bands,
    required this.firstDayLeft,
    required this.sectionRaw,
    required this.sectionShort,
  });

  final int lineIndex;
  final double centerY;
  final double height;
  final List<_Band> bands;
  final double firstDayLeft;
  final String? sectionRaw;
  final String? sectionShort;
}

class _ClassifiedCell {
  const _ClassifiedCell({required this.cell, required this.band});

  final _Cell cell;
  final _Band? band;
}

_Role _roleForHeaderText(String text) {
  final folded = _fold(text);
  if (RegExp(r'(hora|horario|horas|hour|time)').hasMatch(folded)) {
    return _Role.time;
  }
  if (RegExp(r'(materia|asignatura|subject|course|clase|class|unidad|curso)')
      .hasMatch(folded)) {
    return _Role.subject;
  }
  if (RegExp(
    r'(salon|aula|edf|edificio|ubicaci|ubicacion|room|place|lugar|espacio)',
  ).hasMatch(folded)) {
    return _Role.room;
  }
  if (RegExp(r'(profesor|docente|teacher|instructor|academia|prof)')
      .hasMatch(folded)) {
    return _Role.teacher;
  }
  if (RegExp(
    r'(codigo|clave|nrc|credito|cupo|seccion|grupo|group|observa|plan|carrera|programa)',
  ).hasMatch(folded)) {
    return _Role.ignore;
  }
  return _Role.other;
}

List<_TableHeader> _detectHeaders(
  List<_Line> lines,
  String? Function(int lineIndex) sectionForLine,
) {
  final headers = <_TableHeader>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.cells.length < 2) continue;
    final dayCells = <({int index, int weekday})>[];
    for (var c = 0; c < line.cells.length; c++) {
      final weekday = _parseHeaderDay(line.cells[c].text);
      if (weekday != null) dayCells.add((index: c, weekday: weekday));
    }
    if (dayCells.length < 2) continue;
    var ascending = true;
    for (var k = 1; k < dayCells.length; k++) {
      if (dayCells[k].weekday <= dayCells[k - 1].weekday) {
        ascending = false;
        break;
      }
    }
    if (!ascending) continue;

    // Reject data rows that happen to contain two single-letter day codes
    // (for example "L 1900-2059 S 1000-1259 ..."): a real header is mostly
    // made of day names and known column labels.
    final dayIndexes = {for (final d in dayCells) d.index};
    var recognized = 0;
    for (var c = 0; c < line.cells.length; c++) {
      if (dayIndexes.contains(c) ||
          _roleForHeaderText(line.cells[c].text) != _Role.other) {
        recognized++;
      }
    }
    if (recognized < (line.cells.length * 0.6).ceil()) continue;

    final centers = line.cells.map((cell) => cell.centerX).toList();
    final spacings = <double>[];
    for (var k = 1; k < centers.length; k++) {
      spacings.add(centers[k] - centers[k - 1]);
    }
    spacings.sort();
    final spacing = spacings.isEmpty
        ? 40.0
        : math.max(spacings[spacings.length ~/ 2], 10.0);

    final bands = <_Band>[];
    for (var k = 0; k < line.cells.length; k++) {
      final cell = line.cells[k];
      final weekday = _parseHeaderDay(cell.text);
      final isDay = weekday != null;
      double left;
      double right;
      if (k == 0) {
        left = isDay ? centers[k] - spacing * 0.5 : double.negativeInfinity;
      } else {
        left = (centers[k - 1] + centers[k]) / 2;
      }
      if (k == line.cells.length - 1) {
        right = isDay ? centers[k] + spacing * 0.5 : double.infinity;
      } else {
        right = (centers[k] + centers[k + 1]) / 2;
      }
      final role = isDay ? _Role.day : _roleForHeaderText(cell.text);
      bands.add(_Band(left: left, right: right, role: role, weekday: weekday));
    }

    final firstDayIndex = dayCells.first.index;
    final sectionRaw = sectionForLine(i);
    headers.add(
      _TableHeader(
        lineIndex: i,
        centerY: line.centerY,
        height: line.height,
        bands: bands,
        firstDayLeft: line.cells[firstDayIndex].left,
        sectionRaw: sectionRaw,
        sectionShort: _shortSectionLabel(sectionRaw),
      ),
    );
  }
  return headers;
}

_Band? _bandFor(List<_Band> bands, double x) {
  for (final band in bands) {
    if (band.contains(x)) return band;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

class _RawEntry {
  _RawEntry({
    required this.subject,
    required this.weekday,
    required this.start,
    required this.end,
    required this.room,
    required this.teacher,
    required this.sectionRaw,
    required this.sectionShort,
  });

  final String subject;
  final int weekday;
  final int start;
  int end;
  final String? room;
  final String? teacher;
  final String? sectionRaw;
  final String? sectionShort;
}

class _Details {
  const _Details({this.subject, this.room, this.teacher});

  final String? subject;
  final String? room;
  final String? teacher;
}

class _Slot {
  const _Slot({required this.weekdays, required this.start, required this.end});

  final List<int> weekdays;
  final int start;
  final int end;
}

class _DayPhrase {
  const _DayPhrase({
    required this.startIndex,
    required this.endIndex,
    required this.weekdays,
  });

  final int startIndex;
  final int endIndex;
  final List<int> weekdays;
}

class _TimeMatch {
  const _TimeMatch({
    required this.startIndex,
    required this.endIndex,
    required this.start,
    required this.end,
  });

  final int startIndex;
  final int endIndex;
  final int start;
  final int end;
}

class _ScheduleParser {
  final List<_RawEntry> _entries = [];

  void _addPage(ScheduleTextPage page) {
    final lines = _buildLines(page.runs);
    if (lines.isEmpty) return;
    final headers = _detectHeaders(
      lines,
      (index) => _sectionLineAbove(lines, index),
    );
    final tableLines = <int>{};
    final headerLines = <int>{for (final header in headers) header.lineIndex};
    for (var h = 0; h < headers.length; h++) {
      final endIndex = h + 1 < headers.length
          ? headers[h + 1].lineIndex
          : lines.length;
      for (var i = headers[h].lineIndex; i < endIndex; i++) {
        tableLines.add(i);
      }
    }

    for (var i = 0; i < lines.length; i++) {
      if (tableLines.contains(i)) continue;
      _parseLineSlots(lines[i]);
    }

    for (var h = 0; h < headers.length; h++) {
      final header = headers[h];
      final endIndex = h + 1 < headers.length
          ? headers[h + 1].lineIndex
          : lines.length;
      _parseTableRegion(lines, header, endIndex, headerLines);
    }
  }

  String? _sectionLineAbove(List<_Line> lines, int headerIndex) {
    final header = lines[headerIndex];
    for (var k = headerIndex - 1; k >= 0 && k >= headerIndex - 2; k--) {
      final line = lines[k];
      final gap = line.centerY - header.centerY;
      if (gap > math.max(48.0, header.height * 6)) break;
      if (_sectionPattern.hasMatch(line.text)) return line.text.trim();
    }
    return null;
  }

  void _addEntry({
    required String subject,
    required int weekday,
    required int start,
    required int end,
    String? room,
    String? teacher,
    String? sectionRaw,
    String? sectionShort,
  }) {
    final trimmedSubject = subject.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (trimmedSubject.isEmpty) return;
    if (weekday < 1 || weekday > 7) return;
    if (start < 0 || start > 1439 || end < 1 || end > 1440) return;
    if (end <= start) return;
    _entries.add(
      _RawEntry(
        subject: trimmedSubject,
        weekday: weekday,
        start: start,
        end: end,
        room: _cleanNullable(room == null ? null : _normalizeRoom(room)),
        teacher: _cleanNullable(teacher),
        sectionRaw: sectionRaw,
        sectionShort: sectionShort,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Pass A: rows/lines with day tokens next to time ranges
  // -------------------------------------------------------------------------

  void _parseLineSlots(_Line line) {
    final text = line.text;
    if (text.isEmpty) return;
    final timeMatches = <_TimeMatch>[];
    for (final match in _timeRangePattern.allMatches(text)) {
      final parsed = _parseTimeGroups(match);
      if (parsed == null) continue;
      timeMatches.add(
        _TimeMatch(
          startIndex: match.start,
          endIndex: match.end,
          start: parsed.start,
          end: parsed.end,
        ),
      );
    }
    if (timeMatches.isEmpty) return;

    final consumed = List<bool>.filled(text.length, false);
    final slots = <_Slot>[];
    final unmatched = <_TimeMatch>[];
    var cursor = 0;
    var i = 0;
    while (i < timeMatches.length) {
      final tm = timeMatches[i];
      if (tm.startIndex < cursor) {
        i++;
        continue;
      }
      final prefix = text.substring(cursor, tm.startIndex);
      final before = _matchDayPhraseSuffix(prefix);
      if (before != null) {
        final phraseStartAbs = cursor + before.startIndex;
        final times = <({int start, int end})>[(start: tm.start, end: tm.end)];
        var lastEnd = tm.endIndex;
        var j = i + 1;
        while (j < timeMatches.length) {
          final next = timeMatches[j];
          final between = text.substring(lastEnd, next.startIndex);
          if (!RegExp(r'^\s*,\s*$').hasMatch(between)) break;
          times.add((start: next.start, end: next.end));
          lastEnd = next.endIndex;
          j++;
        }
        final days = before.weekdays;
        if (days.length == times.length) {
          for (var k = 0; k < days.length; k++) {
            slots.add(
              _Slot(
                weekdays: [days[k]],
                start: times[k].start,
                end: times[k].end,
              ),
            );
          }
        } else {
          for (final day in days) {
            for (final time in times) {
              slots.add(
                _Slot(weekdays: [day], start: time.start, end: time.end),
              );
            }
          }
        }
        _markRange(consumed, phraseStartAbs, lastEnd);
        cursor = lastEnd;
        i = j;
        continue;
      }

      final after = text.substring(tm.endIndex);
      final afterMatch = _matchDayPhrasePrefix(after);
      if (afterMatch != null) {
        final phraseEndAbs = tm.endIndex + afterMatch.endIndex;
        for (final day in afterMatch.weekdays) {
          slots.add(_Slot(weekdays: [day], start: tm.start, end: tm.end));
        }
        _markRange(consumed, tm.startIndex, phraseEndAbs);
        cursor = phraseEndAbs;
        i++;
        continue;
      }

      unmatched.add(tm);
      cursor = tm.endIndex;
      i++;
    }

    // Fallback for lines like "Lunes Matemáticas 7:00-9:00" where the day name
    // is not adjacent to the time range.
    if (unmatched.isNotEmpty) {
      final lineDays = <int>[];
      final daySpans = <({int start, int end})>[];
      for (final match in _dayNameAnyPattern.allMatches(text)) {
        final weekday = _weekdayForName(match.group(0)!);
        if (weekday == null) continue;
        if (_isRangeConsumed(consumed, match.start, match.end)) continue;
        if (!lineDays.contains(weekday)) lineDays.add(weekday);
        daySpans.add((start: match.start, end: match.end));
      }
      if (lineDays.isNotEmpty) {
        for (final tm in unmatched) {
          for (final day in lineDays) {
            slots.add(_Slot(weekdays: [day], start: tm.start, end: tm.end));
          }
          _markRange(consumed, tm.startIndex, tm.endIndex);
        }
        for (final span in daySpans) {
          _markRange(consumed, span.start, span.end);
        }
      }
    }
    if (slots.isEmpty) return;

    final buffer = StringBuffer();
    for (var c = 0; c < text.length; c++) {
      buffer.write(consumed[c] ? ' ' : text[c]);
    }
    final leftover = buffer.toString().trim();
    final details = _deriveDetails(
      leftover
          .split(RegExp(r'\s+'))
          .where((token) => token.isNotEmpty)
          .toList(),
    );
    final subject = details.subject;
    if (subject == null) return;
    for (final slot in slots) {
      if (slot.end <= slot.start) continue;
      for (final day in slot.weekdays) {
        _addEntry(
          subject: subject,
          weekday: day,
          start: slot.start,
          end: slot.end,
          room: details.room,
          teacher: details.teacher,
          sectionRaw: null,
          sectionShort: null,
        );
      }
    }
  }

  // -------------------------------------------------------------------------
  // Pass B: day-column tables and timetable grids
  // -------------------------------------------------------------------------

  void _parseTableRegion(
    List<_Line> lines,
    _TableHeader header,
    int endIndex,
    Set<int> headerLines,
  ) {
    final singleLabels = <({int lineIndex, int start})>[];
    for (var i = header.lineIndex + 1; i < endIndex; i++) {
      final line = lines[i];
      final label = _findTimeLabel(line, header);
      if (label != null && label.end == null) {
        singleLabels.add((lineIndex: i, start: label.start));
      }
    }

    String? lastSubject;
    for (var i = header.lineIndex + 1; i < endIndex; i++) {
      if (headerLines.contains(i)) continue;
      final line = lines[i];
      final classified = <_ClassifiedCell>[];
      for (final cell in line.cells) {
        classified.add(
          _ClassifiedCell(
            cell: cell,
            band: _bandFor(header.bands, cell.centerX),
          ),
        );
      }

      final insideDayTimes = <({_ClassifiedCell item, int start, int end})>[];
      for (final item in classified) {
        final band = item.band;
        if (band == null || band.role != _Role.day) continue;
        final range = _parseTimeRangeInText(item.cell.text);
        if (range != null) {
          insideDayTimes.add((item: item, start: range.start, end: range.end));
        }
      }

      final outsideTimes = <({_ClassifiedCell item, int start, int? end})>[];
      for (final item in classified) {
        final band = item.band;
        if (band != null && band.role == _Role.day) continue;
        final allowSingle =
            (band != null && band.role == _Role.time) ||
            item.cell.centerX < header.firstDayLeft;
        final parsed = _parseTimeCell(item.cell.text, allowSingle: allowSingle);
        if (parsed != null) {
          outsideTimes.add((item: item, start: parsed.start, end: parsed.end));
        }
      }

      // Case A: one timetable row with a time slot and cells under day columns.
      if (insideDayTimes.isEmpty && outsideTimes.isNotEmpty) {
        final byDay = <int, List<_Cell>>{};
        for (final item in classified) {
          final band = item.band;
          if (band == null || band.role != _Role.day) continue;
          if (outsideTimes.any((t) => identical(t.item.cell, item.cell))) {
            continue;
          }
          byDay.putIfAbsent(band.weekday!, () => []).add(item.cell);
        }
        if (byDay.isEmpty) continue;
        final timeItem = outsideTimes.first;
        final end =
            timeItem.end ??
            _nextSingleTimeEnd(singleLabels, i, timeItem.start) ??
            timeItem.start + 60;
        if (end <= timeItem.start) continue;
        for (final entry in byDay.entries) {
          final cells = entry.value..sort((a, b) => a.left.compareTo(b.left));
          final text = cells.map((cell) => cell.text).join(' ');
          final details = _parseCellContent(text);
          final subject = details.subject;
          if (subject == null) continue;
          _addEntry(
            subject: subject,
            weekday: entry.key,
            start: timeItem.start,
            end: end,
            room: details.room,
            teacher: details.teacher,
            sectionRaw: header.sectionRaw,
            sectionShort: header.sectionShort,
          );
        }
        continue;
      }

      // Case B: subject row with time ranges placed under day columns.
      if (insideDayTimes.isEmpty) continue;
      final subjectDetails = _subjectFromRow(classified);
      final subject = subjectDetails ?? lastSubject;
      if (subject == null) continue;
      final room = _roomFromRow(classified, subject);
      final teacher = _teacherFromRow(classified);
      if (subjectDetails != null) lastSubject = subjectDetails;
      for (final time in insideDayTimes) {
        final weekday = time.item.band!.weekday!;
        _addEntry(
          subject: subject,
          weekday: weekday,
          start: time.start,
          end: time.end,
          room: room,
          teacher: teacher,
          sectionRaw: header.sectionRaw,
          sectionShort: header.sectionShort,
        );
      }
    }
  }

  ({int start, int? end})? _findTimeLabel(_Line line, _TableHeader header) {
    for (final cell in line.cells) {
      final band = _bandFor(header.bands, cell.centerX);
      if (band != null && band.role == _Role.day) continue;
      final allowSingle =
          (band != null && band.role == _Role.time) ||
          cell.centerX < header.firstDayLeft;
      final parsed = _parseTimeCell(cell.text, allowSingle: allowSingle);
      if (parsed != null) return parsed;
    }
    return null;
  }

  int? _nextSingleTimeEnd(
    List<({int lineIndex, int start})> labels,
    int lineIndex,
    int start,
  ) {
    for (final label in labels) {
      if (label.lineIndex > lineIndex) return label.start;
    }
    return null;
  }

  String? _subjectFromRow(List<_ClassifiedCell> classified) {
    final subjectCells = <_Cell>[];
    final otherCells = <_Cell>[];
    for (final item in classified) {
      final band = item.band;
      if (band != null && band.role == _Role.day) continue;
      if (band != null && band.role == _Role.ignore) continue;
      if (_parseTimeCell(item.cell.text, allowSingle: true) != null) continue;
      if (band != null && band.role == _Role.room) continue;
      if (band != null && band.role == _Role.teacher) continue;
      if (band != null && band.role == _Role.subject) {
        subjectCells.add(item.cell);
      } else if (band == null || band.role == _Role.other) {
        otherCells.add(item.cell);
      }
    }
    if (subjectCells.isNotEmpty) {
      subjectCells.sort((a, b) => a.left.compareTo(b.left));
      final text = subjectCells.map((cell) => cell.text).join(' ');
      final details = _deriveDetails(_tokens(text));
      if (details.subject != null) return details.subject;
    }
    if (otherCells.isNotEmpty) {
      otherCells.sort((a, b) {
        final byLetters = _letterCount(b.text).compareTo(_letterCount(a.text));
        if (byLetters != 0) return byLetters;
        return a.left.compareTo(b.left);
      });
      final details = _deriveDetails(_tokens(otherCells.first.text));
      if (details.subject != null) return details.subject;
    }
    return null;
  }

  String? _roomFromRow(List<_ClassifiedCell> classified, String subject) {
    for (final item in classified) {
      final band = item.band;
      if (band == null || band.role != _Role.room) continue;
      final room = _extractRoomFromText(item.cell.text);
      if (room != null) return room;
    }
    for (final item in classified) {
      final band = item.band;
      if (band != null &&
          (band.role == _Role.day ||
              band.role == _Role.ignore ||
              band.role == _Role.teacher ||
              band.role == _Role.room)) {
        continue;
      }
      if (_parseTimeCell(item.cell.text, allowSingle: true) != null) continue;
      if (_fold(item.cell.text) == _fold(subject)) continue;
      final room = _extractRoomFromText(item.cell.text);
      if (room != null) return room;
    }
    return null;
  }

  String? _teacherFromRow(List<_ClassifiedCell> classified) {
    final parts = <String>[];
    for (final item in classified) {
      final band = item.band;
      if (band == null || band.role != _Role.teacher) continue;
      if (_parseTimeCell(item.cell.text, allowSingle: false) != null) continue;
      if (item.cell.text.trim().isEmpty) continue;
      parts.add(item.cell.text.trim());
    }
    if (parts.isEmpty) return null;
    return _cleanTeacher(parts.join(' '));
  }

  // -------------------------------------------------------------------------
  // Final assembly
  // -------------------------------------------------------------------------

  ParsedSchedule _finish() {
    final deduped = <_RawEntry>[];
    final seen = <String>{};
    for (final entry in _entries) {
      final key = [
        entry.sectionShort ?? '',
        _fold(entry.subject),
        entry.weekday,
        entry.start,
        entry.end,
        _fold(entry.room ?? ''),
      ].join('|');
      if (seen.add(key)) deduped.add(entry);
    }

    // Merge contiguous blocks of the same subject on the same day.
    deduped.sort((a, b) {
      var c = (a.sectionShort ?? '').compareTo(b.sectionShort ?? '');
      if (c != 0) return c;
      c = _fold(a.subject).compareTo(_fold(b.subject));
      if (c != 0) return c;
      c = a.weekday.compareTo(b.weekday);
      if (c != 0) return c;
      c = _fold(a.room ?? '').compareTo(_fold(b.room ?? ''));
      if (c != 0) return c;
      return a.start.compareTo(b.start);
    });
    final merged = <_RawEntry>[];
    for (final entry in deduped) {
      if (merged.isNotEmpty) {
        final previous = merged.last;
        if ((previous.sectionShort ?? '') == (entry.sectionShort ?? '') &&
            _fold(previous.subject) == _fold(entry.subject) &&
            previous.weekday == entry.weekday &&
            _fold(previous.room ?? '') == _fold(entry.room ?? '') &&
            previous.end == entry.start) {
          previous.end = entry.end;
          continue;
        }
      }
      merged.add(entry);
    }

    final rawsByShort = <String, Set<String>>{};
    for (final entry in merged) {
      final short = entry.sectionShort;
      final raw = entry.sectionRaw;
      if (short != null && raw != null) {
        rawsByShort
            .putIfAbsent(short, () => <String>{})
            .add(_cleanSectionRaw(raw));
      }
    }

    final sections = <String>[];
    final classes = <ParsedScheduleClass>[];
    for (final entry in merged) {
      String? section;
      final short = entry.sectionShort;
      if (short != null) {
        final raws = rawsByShort[short]!;
        section = raws.length > 1 ? _cleanSectionRaw(entry.sectionRaw!) : short;
        if (!sections.contains(section)) sections.add(section);
      }
      classes.add(
        ParsedScheduleClass(
          draft: ScannedClass(
            subjectName: entry.subject,
            weekday: entry.weekday,
            startMinute: entry.start,
            endMinute: entry.end,
            room: entry.room,
            teacherName: entry.teacher,
          ),
          section: section,
        ),
      );
    }

    classes.sort((a, b) {
      var c = a.draft.weekday.compareTo(b.draft.weekday);
      if (c != 0) return c;
      c = a.draft.startMinute.compareTo(b.draft.startMinute);
      if (c != 0) return c;
      c = a.draft.endMinute.compareTo(b.draft.endMinute);
      if (c != 0) return c;
      c = _fold(a.draft.subjectName).compareTo(_fold(b.draft.subjectName));
      if (c != 0) return c;
      return _fold(a.section ?? '').compareTo(_fold(b.section ?? ''));
    });

    final limited = classes.length > maxParsedScheduleClasses
        ? classes.sublist(0, maxParsedScheduleClasses)
        : classes;
    return ParsedSchedule(classes: limited, sections: sections);
  }
}

// ---------------------------------------------------------------------------
// Day / time parsing helpers
// ---------------------------------------------------------------------------

String _fold(String input) {
  const replacements = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
  };
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString();
}

int? _weekdayForName(String token) {
  final cleaned = _fold(token).replaceAll(RegExp(r'[^a-z]'), '');
  return _dayNameMap[cleaned];
}

int? _parseHeaderDay(String text) {
  final cleaned = _fold(text).replaceAll(RegExp(r'[^a-z]'), '');
  if (cleaned.isEmpty) return null;
  return _headerDayMap[cleaned];
}

List<int> _weekdaysFromNamePhrase(String phrase) {
  final folded = _fold(phrase);
  final rangeMatch = RegExp(r'^\s*([a-z]+)\.?\s+a\s+([a-z]+)\.?\s*$')
      .firstMatch(folded);
  if (rangeMatch != null) {
    final from = _dayNameMap[rangeMatch.group(1)!];
    final to = _dayNameMap[rangeMatch.group(2)!];
    if (from != null && to != null) {
      final result = <int>[];
      var day = from;
      for (var guard = 0; guard < 7; guard++) {
        result.add(day);
        if (day == to) break;
        day = day % 7 + 1;
      }
      return result;
    }
  }
  final words = folded
      .split(RegExp(r'[^a-z]+'))
      .where((word) => word.isNotEmpty)
      .toList();
  final weekdays = <int>[];
  var i = 0;
  while (i < words.length) {
    final day = _dayNameMap[words[i]];
    if (day == null) {
      i++;
      continue;
    }
    if (i + 2 < words.length && words[i + 1] == 'a') {
      final to = _dayNameMap[words[i + 2]];
      if (to != null) {
        var current = day;
        for (var guard = 0; guard < 7; guard++) {
          if (!weekdays.contains(current)) weekdays.add(current);
          if (current == to) break;
          current = current % 7 + 1;
        }
        i += 3;
        continue;
      }
    }
    if (!weekdays.contains(day)) weekdays.add(day);
    i++;
  }
  return weekdays;
}

List<int> _weekdaysFromCodes(String phrase) {
  final trimmed = phrase.trim();
  final tokens = trimmed.contains(RegExp(r'[,/&]'))
      ? trimmed.split(RegExp(r'[,/&]')).map((token) => token.trim())
      : [trimmed];
  final weekdays = <int>[];
  for (final token in tokens) {
    if (token.isEmpty) continue;
    final special = _buapSpecialCodes[token.toLowerCase()];
    List<int>? days;
    if (special != null) {
      days = special;
    } else {
      final mapped = <int>[];
      var valid = true;
      for (final rune in token.runes) {
        final day = _dayCodeMap[String.fromCharCode(rune).toLowerCase()];
        if (day == null) {
          valid = false;
          break;
        }
        mapped.add(day);
      }
      if (valid) days = mapped;
    }
    if (days == null) continue;
    for (final day in days) {
      if (!weekdays.contains(day)) weekdays.add(day);
    }
  }
  weekdays.sort();
  return weekdays;
}

_DayPhrase? _matchDayPhraseSuffix(String text) {
  if (text.trim().isEmpty) return null;
  final nameMatch = _dayNameSuffixPattern.firstMatch(text);
  if (nameMatch != null) {
    final weekdays = _weekdaysFromNamePhrase(nameMatch.group(0)!);
    if (weekdays.isNotEmpty) {
      return _DayPhrase(
        startIndex: nameMatch.start,
        endIndex: nameMatch.end,
        weekdays: weekdays,
      );
    }
  }
  final codeMatch = _dayCodeSuffixPattern.firstMatch(text);
  if (codeMatch != null) {
    final weekdays = _weekdaysFromCodes(codeMatch.group(0)!);
    if (weekdays.isNotEmpty) {
      return _DayPhrase(
        startIndex: codeMatch.start,
        endIndex: codeMatch.end,
        weekdays: weekdays,
      );
    }
  }
  return null;
}

_DayPhrase? _matchDayPhrasePrefix(String text) {
  if (text.trim().isEmpty) return null;
  var offset = 0;
  // Tolerate "hrs" between the end time and the day name ("07:00-09:00 hrs Lunes").
  final hrPrefix = RegExp(
    r'^\s*(?:hrs?\.?|horas?)\s+',
    caseSensitive: false,
  ).firstMatch(text);
  if (hrPrefix != null) offset = hrPrefix.end;
  final remaining = text.substring(offset);
  final nameMatch = _dayNamePrefixPattern.firstMatch(remaining);
  if (nameMatch != null) {
    final weekdays = _weekdaysFromNamePhrase(nameMatch.group(0)!);
    if (weekdays.isNotEmpty) {
      return _DayPhrase(
        startIndex: offset + nameMatch.start,
        endIndex: offset + nameMatch.end,
        weekdays: weekdays,
      );
    }
  }
  final codeMatch = _dayCodePrefixPattern.firstMatch(remaining);
  if (codeMatch != null) {
    final weekdays = _weekdaysFromCodes(codeMatch.group(0)!);
    if (weekdays.isNotEmpty) {
      return _DayPhrase(
        startIndex: offset + codeMatch.start,
        endIndex: offset + codeMatch.end,
        weekdays: weekdays,
      );
    }
  }
  return null;
}

({int start, int end})? _parseTimeGroups(Match match) {
  final start = _minutesFromGroups(
    match.group(1),
    match.group(2),
    match.group(3),
    match.group(4),
  );
  final end = _minutesFromGroups(
    match.group(5),
    match.group(6),
    match.group(7),
    match.group(8),
  );
  if (start == null || end == null || end <= start) return null;
  return (start: start, end: end);
}

int? _minutesFromGroups(
  String? colonHour,
  String? colonMinute,
  String? compact,
  String? bareHour,
) {
  int hour;
  int minute;
  if (colonHour != null) {
    hour = int.parse(colonHour);
    minute = int.parse(colonMinute!);
  } else if (compact != null) {
    if (compact.length < 3) return null;
    hour = int.parse(compact.substring(0, compact.length - 2));
    minute = int.parse(compact.substring(compact.length - 2));
  } else if (bareHour != null) {
    hour = int.parse(bareHour);
    minute = 0;
  } else {
    return null;
  }
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return hour * 60 + minute;
}

({int start, int end})? _tryParseRange(String text) {
  final match = _timeRangePattern.firstMatch(text);
  if (match == null) return null;
  if (text.substring(0, match.start).trim().isNotEmpty) return null;
  final rest = text.substring(match.end).trim();
  if (rest.isNotEmpty &&
      !RegExp(r'^(?:hrs?\.?|h|horas?)$', caseSensitive: false).hasMatch(rest)) {
    return null;
  }
  return _parseTimeGroups(match);
}

({int start, int end})? _parseTimeRangeInText(String text) {
  for (final match in _timeRangePattern.allMatches(text)) {
    final parsed = _parseTimeGroups(match);
    if (parsed != null) return parsed;
  }
  return null;
}

({int start, int? end})? _parseTimeCell(
  String text, {
  required bool allowSingle,
}) {
  final cleaned = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (cleaned.isEmpty) return null;
  final range = _tryParseRange(cleaned);
  if (range != null) return (start: range.start, end: range.end);
  if (!allowSingle) return null;

  final colon = RegExp(
    r'^(\d{1,2})[:.](\d{2})(?:\s*(?:hrs?\.?|h))?$',
    caseSensitive: false,
  ).firstMatch(cleaned);
  if (colon != null) {
    final hour = int.parse(colon.group(1)!);
    final minute = int.parse(colon.group(2)!);
    if (hour <= 23 && minute <= 59) {
      return (start: hour * 60 + minute, end: null);
    }
  }
  final compact = RegExp(
    r'^(\d{3,4})(?:\s*(?:hrs?\.?|h))?$',
    caseSensitive: false,
  ).firstMatch(cleaned);
  if (compact != null) {
    final value = compact.group(1)!;
    final hour = int.parse(value.substring(0, value.length - 2));
    final minute = int.parse(value.substring(value.length - 2));
    if (hour <= 23 && minute <= 59) {
      return (start: hour * 60 + minute, end: null);
    }
  }
  final hourOnly = RegExp(
    r'^(\d{1,2})\s*(?:hrs?\.?|h)$',
    caseSensitive: false,
  ).firstMatch(cleaned);
  if (hourOnly != null) {
    final hour = int.parse(hourOnly.group(1)!);
    if (hour <= 23) return (start: hour * 60, end: null);
  }
  if (RegExp(r'^\d{1,2}$').hasMatch(cleaned)) {
    final hour = int.parse(cleaned);
    if (hour <= 23) return (start: hour * 60, end: null);
  }
  return null;
}

void _markRange(List<bool> consumed, int start, int end) {
  final from = math.max(0, math.min(start, consumed.length));
  final to = math.max(from, math.min(end, consumed.length));
  for (var i = from; i < to; i++) {
    consumed[i] = true;
  }
}

bool _isRangeConsumed(List<bool> consumed, int start, int end) {
  final from = math.max(0, math.min(start, consumed.length));
  final to = math.max(from, math.min(end, consumed.length));
  for (var i = from; i < to; i++) {
    if (!consumed[i]) return false;
  }
  return to > from;
}

// ---------------------------------------------------------------------------
// Subject / room / teacher extraction
// ---------------------------------------------------------------------------

List<String> _tokens(String text) => text
    .split(RegExp(r'\s+'))
    .map((token) => token.trim())
    .where((token) => token.isNotEmpty)
    .toList();

bool _hasLetter(String text) =>
    RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(text);

int _letterCount(String text) =>
    RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').allMatches(text).length;

String? _cleanNullable(String? value) {
  if (value == null) return null;
  final cleaned = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return cleaned.isEmpty ? null : cleaned;
}

/// Removes spacing artifacts inside codes like `COM 3/101` (text extraction
/// sometimes widens the gap between letters and digits).
String _normalizeRoom(String room) {
  final cleaned = room.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.contains('/') || cleaned.contains('-')) {
    final compact = cleaned.replaceAll(' ', '');
    // Keep labels such as "Aula 101" or "Lab 2" readable.
    if (RegExp(r'^[A-Za-z]+$').hasMatch(compact)) return cleaned;
    if (RegExp(
      r'^(?:aula|salon|sal[oó]n|lab|laboratorio|edif|edificio|modulo|bloque|room|classroom)[-_]?\d+[A-Za-z]?$',
      caseSensitive: false,
    ).hasMatch(compact)) {
      return cleaned;
    }
    return compact;
  }
  return cleaned;
}

String _cleanSectionRaw(String raw) =>
    raw.replaceAll(RegExp(r'\s+'), ' ').trim();

String? _shortSectionLabel(String? raw) {
  if (raw == null) return null;
  final match = _sectionPattern.firstMatch(raw);
  if (match == null) return null;
  final captured = match.group(1);
  if (captured == null || captured.isEmpty) return null;
  final folded = _fold(match.group(0)!);
  final String word;
  if (folded.startsWith('secci') || folded.startsWith('seccion')) {
    word = 'Sección';
  } else if (folded.startsWith('section')) {
    word = 'Section';
  } else if (folded.startsWith('grupo')) {
    word = 'Grupo';
  } else {
    word = 'Group';
  }
  return '$word $captured';
}

_Details _deriveDetails(List<String> rawTokens) {
  final tokens = <String>[];
  for (final raw in rawTokens) {
    final token = raw.trim();
    if (token.isEmpty) continue;
    if (_separatorOnly.hasMatch(token)) continue;
    if (_observationCode.hasMatch(token)) continue;
    if (_tryParseRange(token) != null) continue;
    tokens.add(token);
  }
  if (tokens.isEmpty) return const _Details();
  final roomMatch = _findRoom(tokens);
  final List<String> before;
  final List<String> after;
  if (roomMatch != null) {
    before = tokens.sublist(0, roomMatch.start);
    after = tokens.sublist(roomMatch.end);
  } else {
    before = tokens;
    after = const [];
  }
  var subject = _subjectFromTokens(before);
  String? teacher;
  if (roomMatch != null) {
    subject ??= _subjectFromTokens(after);
    teacher = _cleanTeacher(after.join(' '));
  } else {
    teacher = null;
  }
  return _Details(subject: subject, room: roomMatch?.room, teacher: teacher);
}

_Details _parseCellContent(String text) => _deriveDetails(_tokens(text));

String? _subjectFromTokens(List<String> input) {
  final tokens = <String>[];
  for (final raw in input) {
    final token = raw.trim();
    if (token.isEmpty) continue;
    if (_separatorOnly.hasMatch(token)) continue;
    if (_observationCode.hasMatch(token)) continue;
    if (_tryParseRange(token) != null) continue;
    if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(token)) continue;
    tokens.add(token);
  }
  if (tokens.isEmpty) return null;

  while (tokens.length > 1 &&
      RegExp(r'^\d{1,3}[.)]?$').hasMatch(tokens.first)) {
    tokens.removeAt(0);
  }
  if (tokens.isEmpty) return null;

  var hasCode = tokens.any(_courseCode.hasMatch);
  // BUAP keys like "ACTS 008" are split into two tokens.
  if (tokens.length >= 3 &&
      _upperLetters.hasMatch(tokens[0]) &&
      RegExp(r'^\d{1,4}$').hasMatch(tokens[1]) &&
      _hasLetter(tokens[2])) {
    tokens.removeRange(0, 2);
    hasCode = true;
  } else if (tokens.length >= 2 &&
      _courseCode.hasMatch(tokens[0]) &&
      _hasLetter(tokens[1])) {
    tokens.removeAt(0);
    hasCode = true;
  }

  while (tokens.length > 1) {
    final last = tokens.last;
    if (_courseCode.hasMatch(last)) {
      tokens.removeLast();
      hasCode = true;
      continue;
    }
    if (_digitsOnly.hasMatch(last) && (hasCode || last.length >= 4)) {
      tokens.removeLast();
      continue;
    }
    break;
  }
  if (tokens.isEmpty) return null;
  final joined = tokens.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (joined.isEmpty || !_hasLetter(joined)) return null;
  final folded = _fold(joined)
      .replaceAll(RegExp(r'[^a-z ]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (_junkSubjects.contains(folded)) return null;
  return joined;
}

class _RoomMatch {
  const _RoomMatch({
    required this.room,
    required this.start,
    required this.end,
  });

  final String room;
  final int start;
  final int end;
}

_RoomMatch? _findRoom(List<String> tokens) {
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    final folded = _fold(token).replaceAll(RegExp(r'[.:]+$'), '');
    if (_roomWord.hasMatch(folded)) {
      if (i + 1 < tokens.length &&
          RegExp(r'^[A-Za-z0-9][A-Za-z0-9/_\-]*$').hasMatch(tokens[i + 1]) &&
          !_separatorOnly.hasMatch(tokens[i + 1])) {
        return _RoomMatch(
          room: '$token ${tokens[i + 1]}',
          start: i,
          end: i + 2,
        );
      }
      return _RoomMatch(room: token, start: i, end: i + 1);
    }
    if (_compositeRoom.hasMatch(token) ||
        _shortRoom.hasMatch(token) ||
        _gluedRoom.hasMatch(token) ||
        _digitalRoom.hasMatch(token)) {
      return _RoomMatch(room: token, start: i, end: i + 1);
    }
  }
  return null;
}

String? _extractRoomFromText(String text) {
  final tokens = _tokens(text);
  final match = _findRoom(tokens);
  if (match != null) return match.room;
  final direct = _roomTokenInText.firstMatch(text);
  return direct?.group(0);
}

String? _cleanTeacher(String text) {
  var working = text;
  final noteMatch = _teacherNotePattern.firstMatch(working);
  if (noteMatch != null) {
    working = working.substring(0, noteMatch.start);
  }
  final blockMatch = _examBlockTailPattern.firstMatch(working);
  if (blockMatch != null) {
    working = working.substring(0, blockMatch.start);
  }
  final tokens = _tokens(working)
      .where((token) => !_observationCode.hasMatch(token))
      .where((token) => !_separatorOnly.hasMatch(token))
      .toList();
  if (tokens.isEmpty) return null;
  final joined = tokens.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (joined.length < 2 || !_hasLetter(joined)) return null;
  if (_fold(joined) == 'por asignar') return null;
  return joined;
}

final RegExp _teacherNotePattern = RegExp(
  r'\b(?:s[oó]lo\s+para\s+nuevo\s+ingreso|solo\s+para\s+nuevo\s+ingreso|'
  r'para\s+nuevo\s+ingreso|nuevo\s+ingreso|cupo\s+limitado|'
  r'no\s+aplica|sin\s+cupo)\b.*$',
  caseSensitive: false,
);

/// Trailing exam-block listings such as `FISS 001 30010` or `ACT0126OT`.
final RegExp _examBlockTailPattern = RegExp(
  r'\s+[A-Z]{2,5}\s*\d{2,4}\s+\d{3,6}\b.*$',
);
