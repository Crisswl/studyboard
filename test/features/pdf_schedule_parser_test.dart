import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/features/schedule_import/domain/pdf_schedule_parser.dart';
import 'package:studyboard/features/schedule_import/domain/schedule_pdf_layout.dart';

ScheduleTextRun _run(
  String text,
  double left,
  double centerY, {
  double width = 80,
  double height = 10,
}) {
  return ScheduleTextRun(
    text: text,
    left: left,
    right: left + width,
    bottom: centerY - height / 2,
    top: centerY + height / 2,
  );
}

ScheduleTextPage _page(List<String> lines) {
  var y = 740.0;
  final runs = <ScheduleTextRun>[];
  for (final line in lines) {
    runs.add(_run(line, 40, y, width: 420));
    y -= 24;
  }
  return ScheduleTextPage(pageNumber: 1, runs: runs);
}

ParsedSchedule _parseLines(List<String> lines) =>
    parseSchedulePdf([_page(lines)]);

String _summary(ParsedScheduleClass item) {
  final d = item.draft;
  return '${d.weekday}:${d.startMinute}-${d.endMinute}:${d.subjectName}'
      '|${d.room ?? '-'}|${d.teacherName ?? '-'}';
}

void main() {
  group('line lists', () {
    test('parses Spanish day names before the time range', () {
      final parsed = _parseLines(['Lunes 07:00-09:00 Matemáticas Aula 3']);
      expect(parsed.classes, hasLength(1));
      final draft = parsed.classes.single.draft;
      expect(draft.subjectName, 'Matemáticas');
      expect(draft.weekday, 1);
      expect(draft.startMinute, 7 * 60);
      expect(draft.endMinute, 9 * 60);
      expect(draft.room, 'Aula 3');
      expect(parsed.sections, isEmpty);
    });

    test('parses day names after the time range and English names', () {
      final parsed = _parseLines([
        'Cálculo Integral 10:00 a 11:30 Lunes Lab 2',
        'Monday 09:00-10:30 Linear Algebra Room 101',
      ]);
      expect(parsed.classes.map(_summary), [
        '1:540-630:Linear Algebra|Room 101|-',
        '1:600-690:Cálculo Integral|Lab 2|-',
      ]);
    });

    test('expands day ranges into one class per weekday', () {
      final parsed = _parseLines([
        'Lunes a Viernes 07:00-08:00 Tutoría Aula 1',
      ]);
      expect(parsed.classes, hasLength(5));
      expect(parsed.classes.map((c) => c.draft.weekday), [1, 2, 3, 4, 5]);
      expect(
        parsed.classes.every((c) => c.draft.subjectName == 'Tutoría'),
        isTrue,
      );
      expect(parsed.classes.every((c) => c.draft.startMinute == 420), isTrue);
      expect(parsed.classes.every((c) => c.draft.endMinute == 480), isTrue);
    });

    test('deduplicates repeated rows and merges contiguous blocks', () {
      final parsed = _parseLines([
        'Lunes 07:00-08:00 Física Aula 3',
        'Lunes 08:00-09:00 Física Aula 3',
        'Lunes 07:00-08:00 Física Aula 3',
      ]);
      expect(parsed.classes.map(_summary), ['1:420-540:Física|Aula 3|-']);
    });

    test('ignores BUAP legends without an explicit time range', () {
      final parsed = _parseLines([
        'L | Lunes',
        'X | Lunes, miércoles y jueves Horario X de 8-10: L y M de 8-10 J de 8-9',
        'Total Créditos: 41',
      ]);
      expect(parsed.classes, isEmpty);
    });

    test('returns no classes for pages without timetable text', () {
      final parsed = parseSchedulePdf([
        const ScheduleTextPage(pageNumber: 1, runs: []),
      ]);
      expect(parsed.classes, isEmpty);
      expect(parsed.sections, isEmpty);
    });
  });

  group('BUAP rows and day codes', () {
    test(
      'parses a programming row with code, NRC, slots, room and teacher',
      () {
        final parsed = _parseLines([
          '1 ACTS 008 Administración Financiera 19491 30 AV 0800-0959 J '
              '0900-0959 1FM6/202 CESAR RAMIREZ VICTOR HUGO',
        ]);
        expect(parsed.classes.map(_summary), [
          '2:480-599:Administración Financiera|1FM6/202|CESAR RAMIREZ VICTOR HUGO',
          '4:540-599:Administración Financiera|1FM6/202|CESAR RAMIREZ VICTOR HUGO',
          '5:480-599:Administración Financiera|1FM6/202|CESAR RAMIREZ VICTOR HUGO',
        ]);
      },
    );

    test('zips day lists with hour lists and parses compact slots', () {
      final parsed = _parseLines([
        '2 ISAU200 Admon. Integral de Riesgos 19594 50 V,S 1600-1759, '
            '1200-1359 J 1600-1659 1FM4/103 REYES GARCIA JORGE LUIS',
      ]);
      expect(parsed.classes.map(_summary), [
        '4:960-1019:Admon. Integral de Riesgos|1FM4/103|REYES GARCIA JORGE LUIS',
        '5:960-1079:Admon. Integral de Riesgos|1FM4/103|REYES GARCIA JORGE LUIS',
        '6:720-839:Admon. Integral de Riesgos|1FM4/103|REYES GARCIA JORGE LUIS',
      ]);
    });

    test('expands special codes X, Y, XX and YY', () {
      final parsed = _parseLines([
        'XX 08:00-10:00 Física Aula 5',
        'YY 10:00-12:00 Química Aula 6',
      ]);
      expect(
        parsed.classes.map((c) => '${c.draft.weekday} ${c.draft.subjectName}'),
        ['1 Física', '2 Química', '3 Física', '5 Química'],
      );
    });

    test('keeps room codes glued to the end time and skips "Por asignar"', () {
      final parsed = _parseLines([
        '1 LFAM251 Físico Química 30495 LM 0800-0959 J 0800-09591FM6/302 '
            'PERSABAL DOMINGUEZ JOSUE FROYLAN',
        '3 ACTS 251 Admon. de Portafolios de Invers 19602 50 LM 0800-0959 '
            'J 0800-0859 1FM4/104 Por asignar',
      ]);
      expect(parsed.classes.map(_summary), [
        '1:480-599:Admon. de Portafolios de Invers|1FM4/104|-',
        '1:480-599:Físico Química|1FM6/302|PERSABAL DOMINGUEZ JOSUE FROYLAN',
        '3:480-599:Admon. de Portafolios de Invers|1FM4/104|-',
        '3:480-599:Físico Química|1FM6/302|PERSABAL DOMINGUEZ JOSUE FROYLAN',
        '4:480-539:Admon. de Portafolios de Invers|1FM4/104|-',
        '4:480-599:Físico Química|1FM6/302|PERSABAL DOMINGUEZ JOSUE FROYLAN',
      ]);
    });

    test('strips observation notes from the teacher cell', () {
      final parsed = _parseLines([
        'ACTS 001 Bases Financ. de la Actuaria I 19733 50 LM 1200-1359 '
            '1FM6/203 RODRIGUEZ ROMANO NANCY HEIDY Sólo para nuevo ingreso.',
      ]);
      final draft = parsed.classes.first.draft;
      expect(draft.subjectName, 'Bases Financ. de la Actuaria I');
      expect(draft.teacherName, 'RODRIGUEZ ROMANO NANCY HEIDY');
      expect(draft.room, '1FM6/203');
    });
  });

  group('day-column tables', () {
    List<ScheduleTextPage> tablePages() {
      return [
        ScheduleTextPage(
          pageNumber: 1,
          runs: [
            // First section header and rows.
            _run('Quinto Semestre - Sección 001', 60, 730, width: 220),
            _run('Materia', 20, 690, width: 50),
            _run('Lunes', 200, 690, width: 40),
            _run('Martes', 300, 690, width: 40),
            _run('Miércoles', 400, 690, width: 70),
            _run('Edf/salón', 500, 690, width: 60),
            _run('Profesor', 600, 690, width: 60),
            _run('Estrategias de la Comunicación', 20, 650, width: 160),
            _run('07:00-09:00', 190, 650, width: 60),
            _run('07:00-09:00', 290, 650, width: 60),
            _run('COM3/101', 480, 650, width: 60),
            _run('Dra. Ana López', 590, 650, width: 90),
            _run('Comunicación Integral', 20, 610, width: 160),
            _run('09:00-11:00', 390, 610, width: 60),
            _run('COM4/105', 480, 610, width: 60),
            _run('Mtro. Luis Pérez', 590, 610, width: 90),
            // Second section header and row.
            _run('Quinto Semestre - Sección 002', 60, 500, width: 220),
            _run('Materia', 20, 460, width: 50),
            _run('Lunes', 200, 460, width: 40),
            _run('Martes', 300, 460, width: 40),
            _run('Miércoles', 400, 460, width: 70),
            _run('Edf/salón', 500, 460, width: 60),
            _run('Profesor', 600, 460, width: 60),
            _run('Taller de Producción', 20, 420, width: 160),
            _run('10:00-12:00', 290, 420, width: 60),
            _run('COM2/101', 480, 420, width: 60),
            _run('Mtro. Carlos Ruiz', 590, 420, width: 90),
          ],
        ),
      ];
    }

    test('reads day columns, section titles, rooms and teachers', () {
      final parsed = parseSchedulePdf(tablePages());
      expect(parsed.sections, ['Sección 001', 'Sección 002']);
      expect(parsed.classes.map(_summary), [
        '1:420-540:Estrategias de la Comunicación|COM3/101|Dra. Ana López',
        '2:420-540:Estrategias de la Comunicación|COM3/101|Dra. Ana López',
        '2:600-720:Taller de Producción|COM2/101|Mtro. Carlos Ruiz',
        '3:540-660:Comunicación Integral|COM4/105|Mtro. Luis Pérez',
      ]);
      expect(parsed.classes.map((c) => c.section), [
        'Sección 001',
        'Sección 001',
        'Sección 002',
        'Sección 001',
      ]);
    });

    test(
      'keeps the same room for rows whose room text comes from a sub-line',
      () {
        final parsed = parseSchedulePdf([
          ScheduleTextPage(
            pageNumber: 1,
            runs: [
              _run('Sección 001', 60, 730, width: 120),
              _run('Materia', 20, 690, width: 50),
              _run('Lunes', 200, 690, width: 40),
              _run('Martes', 300, 690, width: 40),
              _run('Edf/salón', 500, 690, width: 60),
              _run('Profesor', 600, 690, width: 60),
              // Main row centered at 650; room text sits slightly above.
              _run('Redes', 20, 650, width: 50),
              _run('07:00-09:00', 190, 650, width: 60),
              _run('08:00-10:00', 290, 650, width: 60),
              _run('Mtro. Juan Pérez', 590, 650, width: 90),
              _run('Lunes COM3/101 y Martes', 420, 655, width: 140, height: 12),
              _run('COM4/105', 440, 646, width: 50, height: 12),
            ],
          ),
        ]);
        expect(parsed.classes, hasLength(2));
        expect(
          parsed.classes.every((c) => c.draft.subjectName == 'Redes'),
          isTrue,
        );
        expect(
          parsed.classes.every(
            (c) => c.draft.teacherName == 'Mtro. Juan Pérez',
          ),
          isTrue,
        );
        expect(parsed.classes.first.draft.room, 'COM3/101');
      },
    );
  });

  group('timetable grids', () {
    test('reads hourly rows under day columns and merges contiguous slots', () {
      final parsed = parseSchedulePdf([
        ScheduleTextPage(
          pageNumber: 1,
          runs: [
            _run('Hora', 20, 690, width: 40),
            _run('Lunes', 200, 690, width: 40),
            _run('Martes', 320, 690, width: 40),
            _run('Miércoles', 440, 690, width: 70),
            _run('07:00', 30, 650, width: 30),
            _run('Física Aula 3', 150, 650, width: 100),
            _run('Química Lab 1', 290, 650, width: 100),
            _run('08:00', 30, 610, width: 30),
            _run('Física Aula 3', 150, 610, width: 100),
            _run('09:00', 30, 570, width: 30),
            _run('Historia Aula 1', 420, 570, width: 100),
          ],
        ),
      ]);
      expect(parsed.classes.map(_summary), [
        '1:420-540:Física|Aula 3|-',
        '2:420-480:Química|Lab 1|-',
        '3:540-600:Historia|Aula 1|-',
      ]);
    });
  });
}
