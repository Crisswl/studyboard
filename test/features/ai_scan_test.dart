import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/features/ai_scan/data/openai_schedule_scanner.dart';
import 'package:studyboard/features/ai_scan/data/schedule_importer.dart';
import 'package:studyboard/features/ai_scan/domain/scan_result_parser.dart';
import 'package:studyboard/features/ai_scan/domain/schedule_scan.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/schedule/data/schedule_repository_impl.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';

void main() {
  group('parseScannedClasses', () {
    test('parses fenced JSON with Spanish keys and weekday names', () {
      const content = '''
Aquí tienes el horario:
```json
{
  "classes": [
    {
      "materia": "Cálculo II",
      "profesor": "Dra. Gómez",
      "día": "lunes",
      "inicio": "08:00",
      "fin": "09:30",
      "aula": "A-204"
    },
    {
      "subject": "Historia",
      "weekday": 3,
      "start": "10:15",
      "end": "11:45"
    }
  ]
}
```
''';
      final classes = parseScannedClasses(content);
      expect(classes, hasLength(2));
      expect(classes.first.subjectName, 'Cálculo II');
      expect(classes.first.teacherName, 'Dra. Gómez');
      expect(classes.first.weekday, 1);
      expect(classes.first.startMinute, 480);
      expect(classes.first.endMinute, 570);
      expect(classes.first.room, 'A-204');
      expect(classes.last.subjectName, 'Historia');
      expect(classes.last.weekday, 3);
      expect(classes.last.startMinute, 615);
      expect(classes.last.endMinute, 705);
      expect(classes.last.room, isNull);
    });

    test('parses bare arrays, 12-hour times, and English day names', () {
      const content = '''
[
  {"subject": "Physics", "day": "Wednesday", "start": "8:00 am", "end": "9:45 am"},
  {"subject": "Music", "day": "Friday", "start": "2:30 pm", "end": "4:00 pm"}
]
''';
      final classes = parseScannedClasses(content);
      expect(classes, hasLength(2));
      expect(classes.first.weekday, 3);
      expect(classes.first.startMinute, 480);
      expect(classes.first.endMinute, 585);
      expect(classes.last.weekday, 5);
      expect(classes.last.startMinute, 870);
      expect(classes.last.endMinute, 960);
    });

    test('accepts schedule key, integer minutes, and accented day names', () {
      const content =
          '{"schedule":[{"subject":"Arte","weekday":"miércoles","start":600,"end":720}]}';
      final classes = parseScannedClasses(content);
      expect(classes.single.subjectName, 'Arte');
      expect(classes.single.weekday, 3);
      expect(classes.single.startMinute, 600);
      expect(classes.single.endMinute, 720);
    });

    test('skips invalid entries and returns empty for unusable text', () {
      const content = '''
{"classes": [
  {"subject": "", "weekday": 1, "start": "08:00", "end": "09:00"},
  {"subject": "Bad day", "weekday": 8, "start": "08:00", "end": "09:00"},
  {"subject": "Backwards", "weekday": 2, "start": "10:00", "end": "09:00"},
  {"subject": "Bad time", "weekday": 2, "start": "25:00", "end": "26:00"},
  {"subject": "Good", "weekday": 2, "start": "9:00", "end": "10:00"}
]}
''';
      final classes = parseScannedClasses(content);
      expect(classes.map((c) => c.subjectName), ['Good']);
      expect(parseScannedClasses('not json at all'), isEmpty);
      expect(parseScannedClasses('{"classes": "nope"}'), isEmpty);
    });

    test('caps the number of parsed classes', () {
      final content = jsonEncode({
        'classes': [
          for (var i = 0; i < maxScannedClasses + 50; i++)
            {
              'subject': 'Materia $i',
              'weekday': 1,
              'start': '08:00',
              'end': '09:00',
            },
        ],
      });
      final classes = parseScannedClasses(content);
      expect(classes, hasLength(maxScannedClasses));
      expect(classes.last.subjectName, 'Materia ${maxScannedClasses - 1}');
    });
  });

  group('OpenAiScheduleScanner', () {
    final bytes = Uint8List.fromList([137, 80, 78, 71]);

    test('sends a vision request and parses the model content', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': '{"classes":[{"subject":"Redes","weekday":4,"start":"18:00","end":"19:30","room":"Lab 2"}]}',
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final scanner = OpenAiScheduleScanner(client: client);
      final classes = await scanner.scan(
        imageBytes: bytes,
        mimeType: 'image/png',
        endpoint: 'https://ai.example/v1/',
        model: 'vision-model',
        apiKey: ' key-123 ',
      );
      expect(classes.single.subjectName, 'Redes');
      expect(classes.single.weekday, 4);
      expect(classes.single.startMinute, 1080);
      expect(classes.single.endMinute, 1170);
      expect(captured.method, 'POST');
      expect(captured.url.toString(), 'https://ai.example/v1/chat/completions');
      expect(captured.headers['Authorization'], 'Bearer key-123');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['model'], 'vision-model');
      final messages = body['messages'] as List<dynamic>;
      final content =
          (messages.last as Map<String, dynamic>)['content'] as List<dynamic>;
      final imagePart = content.last as Map<String, dynamic>;
      expect(
        (imagePart['image_url'] as Map<String, dynamic>)['url'],
        'data:image/png;base64,${base64Encode(bytes)}',
      );
    });

    test(
      'does not duplicate /chat/completions and supports content parts',
      () async {
        late Uri captured;
        final client = MockClient((request) async {
          captured = request.url;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {
                    'content': [
                      {
                        'type': 'text',
                        'text': '[{"subject":"Química","weekday":1,"start":"07:00","end":"08:00"}]',
                      },
                    ],
                  },
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        final scanner = OpenAiScheduleScanner(client: client);
        final classes = await scanner.scan(
          imageBytes: bytes,
          mimeType: 'image/jpeg',
          endpoint: 'https://ai.example/v1/chat/completions',
          model: '',
          apiKey: 'key',
        );
        expect(captured.toString(), 'https://ai.example/v1/chat/completions');
        expect(classes.single.subjectName, 'Química');
      },
    );

    test('maps errors to scan error kinds', () async {
      Future<ScheduleScanErrorKind> kindFor(
        MockClient client, {
        String apiKey = 'key',
        String endpoint = 'https://ai.example/v1',
      }) async {
        final scanner = OpenAiScheduleScanner(client: client);
        try {
          await scanner.scan(
            imageBytes: bytes,
            mimeType: 'image/png',
            endpoint: endpoint,
            model: 'model',
            apiKey: apiKey,
          );
          fail('expected ScheduleScanException');
        } on ScheduleScanException catch (error) {
          return error.kind;
        }
      }

      var called = false;
      final missingKey = await kindFor(
        MockClient((_) async {
          called = true;
          return http.Response('', 200);
        }),
        apiKey: '  ',
      );
      expect(missingKey, ScheduleScanErrorKind.missingApiKey);
      expect(called, isFalse);

      expect(
        await kindFor(MockClient((_) async => http.Response('', 401))),
        ScheduleScanErrorKind.unauthorized,
      );
      expect(
        await kindFor(MockClient((_) async => http.Response('', 429))),
        ScheduleScanErrorKind.rateLimited,
      );
      expect(
        await kindFor(MockClient((_) async => http.Response('', 500))),
        ScheduleScanErrorKind.server,
      );
      expect(
        await kindFor(MockClient((_) async => http.Response('oops', 200))),
        ScheduleScanErrorKind.invalidResponse,
      );
      expect(
        await kindFor(MockClient((_) async => throw Exception('offline'))),
        ScheduleScanErrorKind.network,
      );
      expect(
        await kindFor(
          MockClient((_) async => http.Response('', 200)),
          endpoint: 'ftp://ai.example',
        ),
        ScheduleScanErrorKind.invalidEndpoint,
      );
      // Plain HTTP to a remote host would leak the API key and the image.
      expect(
        await kindFor(
          MockClient((_) async => http.Response('', 200)),
          endpoint: 'http://ai.example/v1',
        ),
        ScheduleScanErrorKind.insecureEndpoint,
      );
    });

    test('allows plain HTTP for a local OpenAI-compatible server', () async {
      late Uri captured;
      final client = MockClient((request) async {
        captured = request.url;
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': '{"classes":[{"subject":"Local","weekday":2,"start":"10:00","end":"11:00"}]}',
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final scanner = OpenAiScheduleScanner(client: client);
      final classes = await scanner.scan(
        imageBytes: bytes,
        mimeType: 'image/png',
        endpoint: 'http://127.0.0.1:11434/v1',
        model: 'llava',
        apiKey: 'local',
      );
      expect(captured.toString(), 'http://127.0.0.1:11434/v1/chat/completions');
      expect(classes.single.subjectName, 'Local');
    });
  });

  group('ScheduleImporter', () {
    late AppDatabase db;
    late PeriodRepositoryImpl periods;
    late SubjectRepositoryImpl subjects;
    late ScheduleRepositoryImpl schedule;
    late ScheduleImporter importer;
    late String periodId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      periods = PeriodRepositoryImpl(db.periodDao);
      subjects = SubjectRepositoryImpl(db);
      schedule = ScheduleRepositoryImpl(db);
      importer = ScheduleImporter(subjects, schedule);
      periodId = await periods.createPeriod(
        name: '2026',
        kind: AcademicPeriodKind.schoolYear,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        activate: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'creates missing subjects, reuses existing ones, and skips overlaps',
      () async {
        final calcId = await subjects.createSubject(
          periodId: periodId,
          name: 'Cálculo',
          color: 0xFF5481E6,
          teacherName: 'Dra. Gómez',
        );
        await schedule.createBlock(
          subjectId: calcId,
          weekday: 1,
          startMinute: 480,
          endMinute: 570,
          room: 'A-1',
        );

        final result = await importer.importClasses(
          periodId: periodId,
          classes: const [
            ScannedClass(
              subjectName: 'CÁLCULO',
              weekday: 1,
              startMinute: 600,
              endMinute: 660,
              room: 'A-2',
            ),
            ScannedClass(
              subjectName: 'Física',
              weekday: 1,
              startMinute: 500,
              endMinute: 560,
              teacherName: 'Prof. Ruiz',
            ),
            ScannedClass(
              subjectName: 'Física',
              weekday: 2,
              startMinute: 500,
              endMinute: 560,
              teacherName: 'Prof. Ruiz',
            ),
            ScannedClass(
              subjectName: 'Física',
              weekday: 2,
              startMinute: 540,
              endMinute: 600,
            ),
            ScannedClass(
              subjectName: 'Química',
              weekday: 8,
              startMinute: 600,
              endMinute: 660,
            ),
          ],
        );

        expect(result.imported, 2);
        expect(result.skipped, 3);
        expect(result.subjectsCreated, 1);
        final allSubjects = await subjects.getForPeriod(periodId);
        expect(
          allSubjects.map((s) => s.name),
          containsAll(['Cálculo', 'Física']),
        );
        expect(allSubjects.where((s) => s.name == 'Cálculo'), hasLength(1));
        expect(
          allSubjects.singleWhere((s) => s.name == 'Física').teacherName,
          'Prof. Ruiz',
        );
        final blocks = await schedule.getForPeriod(periodId);
        expect(blocks, hasLength(3));
        expect(
          blocks.where((b) => b.weekday == 1).map((b) => b.startMinute),
          containsAll([480, 600]),
        );
        expect(
          blocks.any((b) => b.weekday == 2 && b.startMinute == 500),
          isTrue,
        );
        expect(
          blocks.any((b) => b.weekday == 2 && b.startMinute == 540),
          isFalse,
        );
      },
    );
  });
}
