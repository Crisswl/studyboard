/// One positioned run of text extracted from a PDF page. Coordinates use the
/// PDF page space (origin at the bottom-left, y growing upwards).
class ScheduleTextRun {
  const ScheduleTextRun({
    required this.text,
    required this.left,
    required this.right,
    required this.bottom,
    required this.top,
  });

  final String text;
  final double left;
  final double right;
  final double bottom;
  final double top;

  double get centerY => (bottom + top) / 2;
  double get height => top - bottom;
}

/// Text runs of a single PDF page. The parser is pure Dart so it can be tested
/// without touching real PDF files.
class ScheduleTextPage {
  const ScheduleTextPage({required this.pageNumber, required this.runs});

  final int pageNumber;
  final List<ScheduleTextRun> runs;
}
