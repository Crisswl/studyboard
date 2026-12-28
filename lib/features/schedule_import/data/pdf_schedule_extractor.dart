import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf_document/pdf_document.dart';
import 'package:pdf_graphics/pdf_graphics.dart';

import '../domain/pdf_schedule_parser.dart';
import '../domain/schedule_pdf_layout.dart';

/// Largest timetable PDF accepted (20 MiB). Larger files are almost always a
/// full faculty booklet rather than a personal schedule.
const int maxSchedulePdfBytes = 20 * 1024 * 1024;

/// Largest number of pages read from a PDF. A whole-faculty program fits in
/// this limit while protecting the UI from accidentally loading a book.
const int maxSchedulePdfPages = 40;

enum PdfScheduleError {
  emptyFile,
  tooLarge,
  notPdf,
  tooManyPages,
  unreadable,
  noText,
}

class PdfScheduleException implements Exception {
  const PdfScheduleException(this.kind, {this.details});

  final PdfScheduleError kind;
  final String? details;

  @override
  String toString() =>
      'PdfScheduleException($kind${details == null ? '' : ': $details'})';
}

/// Reads the positioned text of every page of [bytes] and parses timetable
/// classes from it. Runs entirely on the device; the PDF never leaves it.
ParsedSchedule extractScheduleFromPdf(Uint8List bytes) {
  if (bytes.isEmpty) {
    throw const PdfScheduleException(PdfScheduleError.emptyFile);
  }
  if (bytes.length > maxSchedulePdfBytes) {
    throw const PdfScheduleException(PdfScheduleError.tooLarge);
  }
  if (!looksLikePdf(bytes)) {
    throw const PdfScheduleException(PdfScheduleError.notPdf);
  }

  final PdfDocument document;
  try {
    document = PdfDocument.open(bytes);
  } catch (error) {
    throw PdfScheduleException(
      PdfScheduleError.unreadable,
      details: error.toString(),
    );
  }

  final int pageCount;
  try {
    pageCount = document.pageCount;
  } catch (error) {
    throw PdfScheduleException(
      PdfScheduleError.unreadable,
      details: error.toString(),
    );
  }
  if (pageCount <= 0) {
    throw const PdfScheduleException(PdfScheduleError.unreadable);
  }
  if (pageCount > maxSchedulePdfPages) {
    throw const PdfScheduleException(PdfScheduleError.tooManyPages);
  }

  final pages = <ScheduleTextPage>[];
  var totalRuns = 0;
  for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
    final PdfPageText pageText;
    try {
      pageText = PdfTextExtractor.extract(document, pageIndex);
    } catch (_) {
      // A single damaged page should not discard a readable timetable; skip
      // it and keep reading the rest.
      continue;
    }
    final runs = <ScheduleTextRun>[];
    for (final run in pageText.runs) {
      final text = run.text;
      if (text.trim().isEmpty) continue;
      final bounds = run.bounds;
      final left = math.min(bounds.left, bounds.right);
      final right = math.max(bounds.left, bounds.right);
      final bottom = math.min(bounds.bottom, bounds.top);
      final top = math.max(bounds.bottom, bounds.top);
      if (!left.isFinite ||
          !right.isFinite ||
          !bottom.isFinite ||
          !top.isFinite) {
        continue;
      }
      runs.add(
        ScheduleTextRun(
          text: text,
          left: left,
          right: right,
          bottom: bottom,
          top: top,
        ),
      );
    }
    totalRuns += runs.length;
    pages.add(ScheduleTextPage(pageNumber: pageIndex + 1, runs: runs));
  }

  if (totalRuns == 0) {
    throw const PdfScheduleException(PdfScheduleError.noText);
  }
  return parseSchedulePdf(pages);
}

/// Returns true when [bytes] start with a PDF header (allowing a small amount
/// of leading junk, which some generators emit).
bool looksLikePdf(Uint8List bytes) {
  final limit = math.min(bytes.length, 1024);
  const header = '%PDF-';
  final headerBytes = header.codeUnits;
  for (var i = 0; i + headerBytes.length <= limit; i++) {
    var matches = true;
    for (var j = 0; j < headerBytes.length; j++) {
      if (bytes[i + j] != headerBytes[j]) {
        matches = false;
        break;
      }
    }
    if (matches) return true;
  }
  return false;
}
