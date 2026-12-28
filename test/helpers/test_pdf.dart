import 'dart:convert';
import 'dart:typed_data';

/// Builds a tiny valid single-page PDF with Helvetica text lines, used to test
/// the real PDF extraction pipeline without shipping binary fixtures.
///
/// Each entry in [lines] is drawn on its own baseline, top to bottom. Pass an
/// empty list to create a PDF page without any text (like a scanned page).
Uint8List buildTextPdf(List<String> lines, {double fontSize = 11}) {
  final content = StringBuffer();
  var y = 750.0;
  for (final line in lines) {
    if (line.isEmpty) {
      y -= fontSize + 8;
      continue;
    }
    content
      ..write('BT /F1 ${fontSize.toStringAsFixed(1)} Tf 1 0 0 1 40 ')
      ..write(y.toStringAsFixed(1))
      ..write(' Tm (')
      ..write(_escapePdfString(line))
      ..writeln(') Tj ET');
    y -= fontSize + 8;
  }
  return _assemblePdf(content.toString());
}

/// Builds a PDF whose page has an empty content stream (no text operators).
Uint8List buildTextlessPdf() => _assemblePdf('');

String _escapePdfString(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (char == '\\' || char == '(' || char == ')') {
      buffer.write('\\');
      buffer.write(char);
    } else if (rune < 32 || rune > 126) {
      // Helvetica standard encoding: replace unsupported glyphs with '?'.
      buffer.write('?');
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

Uint8List _assemblePdf(String content) {
  final contentBytes = utf8.encode(content);
  final objects = <List<int>>[
    utf8.encode('<< /Type /Catalog /Pages 2 0 R >>'),
    utf8.encode('<< /Type /Pages /Kids [3 0 R] /Count 1 >>'),
    utf8.encode(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /Font << /F1 5 0 R >> >> /Contents 4 0 R >>',
    ),
    [
      ...utf8.encode('<< /Length ${contentBytes.length} >>\nstream\n'),
      ...contentBytes,
      ...utf8.encode('\nendstream'),
    ],
    utf8.encode('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>'),
  ];

  final out = BytesBuilder();
  out.add(utf8.encode('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n'));
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.add(utf8.encode('${i + 1} 0 obj\n'));
    out.add(objects[i]);
    out.add(utf8.encode('\nendobj\n'));
  }
  final xrefOffset = out.length;
  out.add(utf8.encode('xref\n0 ${objects.length + 1}\n'));
  out.add(utf8.encode('0000000000 65535 f \n'));
  for (final offset in offsets) {
    out.add(utf8.encode('${offset.toString().padLeft(10, '0')} 00000 n \n'));
  }
  out.add(
    utf8.encode(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    ),
  );
  return out.toBytes();
}
