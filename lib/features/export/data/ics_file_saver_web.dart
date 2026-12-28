import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String> saveIcsFile({
  required String content,
  required String filename,
}) async {
  final blob = web.Blob(
    <JSString>[content.toJS].toJS,
    web.BlobPropertyBag(type: 'text/calendar;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return filename;
}
