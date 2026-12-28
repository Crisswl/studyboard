import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/network/endpoint_policy.dart';
import '../domain/scan_result_parser.dart';
import '../domain/schedule_scan.dart';
import '../domain/schedule_scanner.dart';

/// Calls an OpenAI-compatible `/chat/completions` endpoint with a vision model
/// using the user's own API key.
class OpenAiScheduleScanner implements ScheduleScanner {
  OpenAiScheduleScanner({
    http.Client? client,
    this.timeout = const Duration(seconds: 60),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  @override
  Future<List<ScannedClass>> scan({
    required Uint8List imageBytes,
    required String mimeType,
    required String endpoint,
    required String model,
    required String apiKey,
  }) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      throw const ScheduleScanException(ScheduleScanErrorKind.missingApiKey);
    }
    final uri = _completionsUri(endpoint);
    final resolvedModel = model.trim().isEmpty ? 'gpt-4o-mini' : model.trim();
    final dataUrl = 'data:$mimeType;base64,${base64Encode(imageBytes)}';
    final body = {
      'model': resolvedModel,
      'temperature': 0,
      'messages': [
        {
          'role': 'system',
          'content': 'You extract weekly class schedules from images. Reply only with valid JSON.',
        },
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text':
                  'Extract every class from this school or university timetable image. '
                  'Return a JSON object with a "classes" array. Each class must have '
                  '"subject" (string), "weekday" (ISO integer 1=Monday..7=Sunday), '
                  '"start" ("HH:mm", 24-hour) and "end" ("HH:mm", 24-hour), plus optional '
                  '"room" and "teacher". Do not invent classes; omit unknown optional fields.',
            },
            {
              'type': 'image_url',
              'image_url': {'url': dataUrl},
            },
          ],
        },
      ],
    };

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Authorization': 'Bearer $key',
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on ScheduleScanException {
      rethrow;
    } on TimeoutException {
      throw const ScheduleScanException(
        ScheduleScanErrorKind.network,
        details: 'timeout',
      );
    } catch (error) {
      throw ScheduleScanException(
        ScheduleScanErrorKind.network,
        details: '$error',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ScheduleScanException(
        ScheduleScanErrorKind.unauthorized,
        details: '${response.statusCode}',
      );
    }
    if (response.statusCode == 429) {
      throw ScheduleScanException(
        ScheduleScanErrorKind.rateLimited,
        details: '429',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ScheduleScanException(
        ScheduleScanErrorKind.server,
        details: '${response.statusCode}',
      );
    }

    final String content;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      content = _extractContent(decoded);
    } on ScheduleScanException {
      rethrow;
    } catch (error) {
      throw ScheduleScanException(
        ScheduleScanErrorKind.invalidResponse,
        details: '$error',
      );
    }
    return parseScannedClasses(content);
  }

  Uri _completionsUri(String endpoint) {
    final raw = endpoint.trim().isEmpty
        ? 'https://api.openai.com/v1'
        : endpoint.trim().replaceAll(RegExp(r'/+$'), '');
    final full = raw.endsWith('/chat/completions')
        ? raw
        : '$raw/chat/completions';
    final uri = Uri.tryParse(full);
    switch (checkEndpoint(uri)) {
      case EndpointStatus.invalid:
        throw const ScheduleScanException(
          ScheduleScanErrorKind.invalidEndpoint,
        );
      case EndpointStatus.insecure:
        throw const ScheduleScanException(
          ScheduleScanErrorKind.insecureEndpoint,
        );
      case EndpointStatus.allowed:
        return uri!;
    }
  }

  String _extractContent(dynamic decoded) {
    if (decoded is! Map) {
      throw const ScheduleScanException(ScheduleScanErrorKind.invalidResponse);
    }
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const ScheduleScanException(ScheduleScanErrorKind.invalidResponse);
    }
    final first = choices.first;
    if (first is! Map) {
      throw const ScheduleScanException(ScheduleScanErrorKind.invalidResponse);
    }
    final message = first['message'];
    if (message is! Map) {
      throw const ScheduleScanException(ScheduleScanErrorKind.invalidResponse);
    }
    final content = message['content'];
    if (content is String) return content;
    if (content is List) {
      final buffer = StringBuffer();
      for (final part in content) {
        if (part is Map && part['text'] is String) {
          buffer.write(part['text'] as String);
        }
      }
      if (buffer.isNotEmpty) return buffer.toString();
    }
    throw const ScheduleScanException(ScheduleScanErrorKind.invalidResponse);
  }
}
