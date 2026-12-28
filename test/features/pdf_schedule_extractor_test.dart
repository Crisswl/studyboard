import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/features/schedule_import/data/pdf_schedule_analyzer.dart';
import 'package:studyboard/features/schedule_import/data/pdf_schedule_extractor.dart';
import 'package:studyboard/features/schedule_import/domain/pdf_schedule_parser.dart';

import '../helpers/test_pdf.dart';

void main() {
  group('extractScheduleFromPdf', () {
    test('extracts positioned text from a real PDF and parses classes', () {
      final bytes = buildTextPdf([
        'HORARIO OTONO 2026',
        'Lunes 07:00-09:00 Matematicas Aula 101',
        'Martes 10:00-12:00 Fisica Lab 2',
        'Miercoles 12:00-14:00 Programacion Aula 3',
      ]);
      final parsed = extractScheduleFromPdf(bytes);
      expect(parsed.classes.map((c) => c.draft.subjectName), [
        'Matematicas',
        'Fisica',
        'Programacion',
      ]);
      final first = parsed.classes.first.draft;
      expect(first.weekday, 1);
      expect(first.startMinute, 420);
      expect(first.endMinute, 540);
      expect(first.room, 'Aula 101');
      expect(parsed.classes[1].draft.weekday, 2);
      expect(parsed.classes[2].draft.weekday, 3);
    });

    test('rejects an empty file', () {
      expect(
        () => extractScheduleFromPdf(Uint8List(0)),
        throwsA(
          isA<PdfScheduleException>().having(
            (e) => e.kind,
            'kind',
            PdfScheduleError.emptyFile,
          ),
        ),
      );
    });

    test('rejects files above the size limit before opening them', () {
      final oversized = Uint8List(maxSchedulePdfBytes + 1)
        ..setRange(0, 5, utf8.encode('%PDF-'));
      expect(
        () => extractScheduleFromPdf(oversized),
        throwsA(
          isA<PdfScheduleException>().having(
            (e) => e.kind,
            'kind',
            PdfScheduleError.tooLarge,
          ),
        ),
      );
    });

    test('rejects files that are not PDFs', () {
      expect(
        () => extractScheduleFromPdf(Uint8List.fromList(utf8.encode('hola'))),
        throwsA(
          isA<PdfScheduleException>().having(
            (e) => e.kind,
            'kind',
            PdfScheduleError.notPdf,
          ),
        ),
      );
    });

    test('rejects unreadable PDF bytes', () {
      final bytes = Uint8List.fromList(utf8.encode('%PDF-1.4\ngarbage'));
      expect(
        () => extractScheduleFromPdf(bytes),
        throwsA(
          isA<PdfScheduleException>().having(
            (e) => e.kind,
            'kind',
            PdfScheduleError.unreadable,
          ),
        ),
      );
    });

    test('reports pages without selectable text', () {
      expect(
        () => extractScheduleFromPdf(buildTextlessPdf()),
        throwsA(
          isA<PdfScheduleException>().having(
            (e) => e.kind,
            'kind',
            PdfScheduleError.noText,
          ),
        ),
      );
    });
  });

  test('local analyzer runs the extractor for a valid PDF', () async {
    final bytes = buildTextPdf(['Lunes 08:00-10:00 Redes Aula 2']);
    final parsed = await const LocalSchedulePdfAnalyzer().analyze(bytes);
    expect(parsed, isA<ParsedSchedule>());
    expect(parsed.classes, hasLength(1));
    expect(parsed.classes.single.draft.subjectName, 'Redes');
    expect(parsed.classes.single.draft.room, 'Aula 2');
  });
}
