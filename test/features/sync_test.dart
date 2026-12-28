import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studyboard/core/database/app_database.dart';
import 'package:studyboard/features/notes/data/note_repository_impl.dart';
import 'package:studyboard/features/periods/data/period_repository_impl.dart';
import 'package:studyboard/features/periods/domain/academic_period.dart';
import 'package:studyboard/features/subjects/data/subject_repository_impl.dart';
import 'package:studyboard/features/sync/data/sync_codec.dart';
import 'package:studyboard/features/sync/data/sync_remote.dart';
import 'package:studyboard/features/sync/data/sync_settings.dart';
import 'package:studyboard/features/sync/domain/sync_service.dart';

class _FakeRemote implements SyncRemote {
  Map<String, dynamic>? snapshot;
  int fetchCount = 0;
  int pushCount = 0;
  Object? fetchError;

  @override
  Future<Map<String, dynamic>?> fetch() async {
    fetchCount += 1;
    if (fetchError != null) throw fetchError!;
    return snapshot;
  }

  @override
  Future<void> push(Map<String, dynamic> snapshot) async {
    pushCount += 1;
    this.snapshot = jsonDecode(jsonEncode(snapshot)) as Map<String, dynamic>;
  }

  @override
  Future<bool> ping() async => snapshot != null;
}

Future<String> _seedPeriod(AppDatabase db, {String name = '2026'}) async {
  final periods = PeriodRepositoryImpl(db.periodDao);
  return periods.createPeriod(
    name: name,
    kind: AcademicPeriodKind.schoolYear,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    activate: true,
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SyncCodec', () {
    test('exports all tables with blobs encoded and imports them', () async {
      final source = AppDatabase.forTesting(NativeDatabase.memory());
      final target = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(source.close);
      addTearDown(target.close);

      final periodId = await _seedPeriod(source);
      final subjectId = await SubjectRepositoryImpl(
        source,
      ).createSubject(periodId: periodId, name: 'Química', color: 0xFF5481E6);
      final notes = NoteRepositoryImpl(source);
      final noteId = await notes.createNote(
        periodId: periodId,
        subjectId: subjectId,
        title: 'Apuntes',
        body: 'Contenido',
      );
      await notes.addAttachment(
        noteId: noteId,
        fileName: 'tabla.txt',
        mimeType: 'text/plain',
        bytes: Uint8List.fromList([1, 2, 3, 250]),
      );

      final codec = SyncCodec(source, now: () => DateTime.utc(2026, 5, 1));
      final snapshot = await codec.exportSnapshot();
      expect(snapshot['format'], SyncCodec.format);
      expect(snapshot['version'], SyncCodec.formatVersion);
      final tables = snapshot['tables'] as Map<String, dynamic>;
      expect(tables.keys, containsAll(SyncCodec.tableNames));
      final attachmentRows = tables['attachments'] as List<dynamic>;
      expect(attachmentRows, hasLength(1));
      expect(
        (attachmentRows.single as Map<String, dynamic>)['data'],
        base64Encode([1, 2, 3, 250]),
      );

      final merge = await SyncCodec(target).merge(snapshot);
      expect(merge.downloaded, greaterThan(0));
      expect(merge.uploaded, 0);
      final subjectRows = await target.select(target.subjects).get();
      expect(subjectRows.single.name, 'Química');
      final noteRows = await target.select(target.notes).get();
      expect(noteRows.single.title, 'Apuntes');
      final attachment = await target.select(target.attachments).getSingle();
      expect(attachment.fileName, 'tabla.txt');
      expect(attachment.data, Uint8List.fromList([1, 2, 3, 250]));
      final periodRows = await target.select(target.academicPeriods).get();
      expect(periodRows.single.isActive, isTrue);
    });

    test('merges per row by updated_at and keeps newer local rows', () async {
      final local = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(local.close);
      final periodId = await _seedPeriod(local);
      final subjects = SubjectRepositoryImpl(
        local,
        now: () => DateTime.utc(2026, 3, 10, 12),
      );
      final subjectId = await subjects.createSubject(
        periodId: periodId,
        name: 'Local',
        color: 0xFF5481E6,
      );
      final localSnapshot = await SyncCodec(local).exportSnapshot();

      final remote =
          jsonDecode(jsonEncode(localSnapshot)) as Map<String, dynamic>;
      final remoteTables = remote['tables'] as Map<String, dynamic>;
      final remoteSubjects = remoteTables['subjects'] as List<dynamic>;
      final remoteSubject = remoteSubjects.single as Map<String, dynamic>;
      // Newer remote edit wins.
      remoteSubject['name'] = 'Remoto';
      remoteSubject['updated_at'] = (remoteSubject['updated_at'] as num) + 1000;
      // A remote-only subject should be added.
      remoteSubjects.add({
        'id': 'remote-subject',
        'period_id': periodId,
        'name': 'Solo remoto',
        'color': 0xFF4CC38A,
        'sort_order': 1,
        'created_at': 1000,
        'updated_at': 1000,
        'deleted_at': null,
      });
      // Remote copy older than a local row should not overwrite it.
      final localNewerId = await SubjectRepositoryImpl(local).createSubject(
        periodId: periodId,
        name: 'Local nuevo',
        color: 0xFF4CC38A,
      );
      final refreshed = await SyncCodec(local).exportSnapshot();
      final refreshedSubjects =
          (refreshed['tables'] as Map<String, dynamic>)['subjects']
              as List<dynamic>;
      final remoteOlder =
          Map<String, dynamic>.from(
              refreshedSubjects.singleWhere(
                (row) => (row as Map)['id'] == localNewerId,
              ) as Map,
            )
            ..['name'] = 'Remoto viejo'
            ..['updated_at'] = 1;
      remoteSubjects.add(remoteOlder);

      final merge = await SyncCodec(local).merge(remote);
      final rows = await local.select(local.subjects).get();
      final byId = {for (final row in rows) row.id: row};
      expect(byId[subjectId]!.name, 'Remoto');
      expect(byId['remote-subject']!.name, 'Solo remoto');
      expect(byId[localNewerId]!.name, 'Local nuevo');
      expect(merge.downloaded, 2);
      expect(merge.uploaded, 1);
    });

    test('propagates newer soft deletes from remote', () async {
      final local = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(local.close);
      final periodId = await _seedPeriod(local);
      final subjectId = await SubjectRepositoryImpl(local)
          .createSubject(periodId: periodId, name: 'Borrar', color: 0xFF5481E6);
      final snapshot = await SyncCodec(local).exportSnapshot();
      final tables = snapshot['tables'] as Map<String, dynamic>;
      final subject =
          (tables['subjects'] as List<dynamic>).single as Map<String, dynamic>;
      subject['deleted_at'] = 9999999999999;
      subject['updated_at'] = 9999999999999;

      await SyncCodec(local).merge(snapshot);
      final row = await (local.select(
        local.subjects,
      )..where((t) => t.id.equals(subjectId))).getSingle();
      expect(row.deletedAt, isNotNull);
      final visible = await SubjectRepositoryImpl(local).getForPeriod(periodId);
      expect(visible, isEmpty);
    });

    test('resolves conflicting active periods to the newest one', () async {
      final source = AppDatabase.forTesting(NativeDatabase.memory());
      final target = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(source.close);
      addTearDown(target.close);
      await _seedPeriod(source, name: '2026');
      final snapshot = await SyncCodec(source).exportSnapshot();
      final tables = snapshot['tables'] as Map<String, dynamic>;
      final periods = tables['academic_periods'] as List<dynamic>;
      final first = periods.single as Map<String, dynamic>;
      final second = Map<String, dynamic>.from(first)
        ..['id'] = 'newer-period'
        ..['name'] = '2027'
        ..['start_date'] = '2027-01-01'
        ..['end_date'] = '2027-12-31'
        ..['is_active'] = 1
        ..['updated_at'] = (first['updated_at'] as num) + 5000;
      periods.add(second);

      await SyncCodec(target).merge(snapshot);
      final rows = await target.select(target.academicPeriods).get();
      expect(rows, hasLength(2));
      expect(rows.where((row) => row.isActive), hasLength(1));
      expect(rows.singleWhere((row) => row.isActive).id, 'newer-period');
    });

    test('rejects malformed snapshots and unsupported versions', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final codec = SyncCodec(db);
      await expectLater(
        codec.merge({'format': 'other', 'version': 1, 'tables': {}}),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncErrorKind.format,
          ),
        ),
      );
      await expectLater(
        codec.merge({
          'format': SyncCodec.format,
          'version': SyncCodec.formatVersion + 1,
          'tables': {},
        }),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncErrorKind.unsupportedVersion,
          ),
        ),
      );
      await expectLater(
        codec.merge({
          'format': SyncCodec.format,
          'version': 1,
          'tables': {
            'subjects': [
              {'id': 'x'},
            ],
          },
        }),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncErrorKind.format,
          ),
        ),
      );
    });
  });

  group('SyncService', () {
    test('uploads on first sync and merges between two devices', () async {
      final a = AppDatabase.forTesting(NativeDatabase.memory());
      final b = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(a.close);
      addTearDown(b.close);
      final remote = _FakeRemote();
      final settings = const SyncSettings(serverUrl: 'https://sync.example');
      final serviceA = SyncService(a, (_) => remote);
      final serviceB = SyncService(b, (_) => remote);

      final periodId = await _seedPeriod(a, name: '2026');
      await SubjectRepositoryImpl(
        a,
      ).createSubject(periodId: periodId, name: 'Álgebra', color: 0xFF5481E6);
      final first = await serviceA.sync(settings);
      expect(first.remoteExisted, isFalse);
      expect(first.uploaded, greaterThan(0));
      expect(remote.pushCount, 1);
      expect(remote.snapshot, isNotNull);
      expect(await serviceA.probe(settings), isTrue);

      final second = await serviceB.sync(settings);
      expect(second.remoteExisted, isTrue);
      expect(second.downloaded, greaterThan(0));
      final subjectsB = await SubjectRepositoryImpl(b).getForPeriod(periodId);
      expect(subjectsB.single.name, 'Álgebra');
      final periodsB = await PeriodRepositoryImpl(b.periodDao).watchAll().first;
      expect(periodsB.single.isActive, isTrue);

      // B adds a subject, syncs; A picks it up on its next sync.
      await SubjectRepositoryImpl(
        b,
      ).createSubject(periodId: periodId, name: 'Geometría', color: 0xFF4CC38A);
      await serviceB.sync(settings);
      await serviceA.sync(settings);
      final subjectsA = await SubjectRepositoryImpl(a).getForPeriod(periodId);
      expect(
        subjectsA.map((s) => s.name),
        containsAll(['Álgebra', 'Geometría']),
      );
    });

    test('maps remote failures through SyncService', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final remote = _FakeRemote()
        ..fetchError = const SyncException(SyncErrorKind.unauthorized);
      final service = SyncService(db, (_) => remote);
      await expectLater(
        service.sync(const SyncSettings(serverUrl: 'https://sync.example')),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncErrorKind.unauthorized,
          ),
        ),
      );
      expect(remote.pushCount, 0);
    });
  });

  group('HttpSyncRemote', () {
    test(
      'fetches snapshots, treats 404 as empty, and pushes with auth',
      () async {
        final requests = <http.Request>[];
        final client = MockClient((request) async {
          requests.add(request);
          if (request.method == 'GET') {
            return http.Response('{"format":"studyboard-sync"}', 200);
          }
          return http.Response('{"status":"ok"}', 200);
        });
        final remote = HttpSyncRemote(
          baseUrl: 'https://sync.example/studyboard',
          token: 'secret',
          client: client,
        );
        final snapshot = await remote.fetch();
        expect(snapshot?['format'], 'studyboard-sync');
        await remote.push({'format': 'studyboard-sync'});
        expect(requests, hasLength(2));
        expect(requests.first.method, 'GET');
        expect(requests.first.headers['Authorization'], 'Bearer secret');
        expect(requests.last.method, 'PUT');
        expect(requests.last.headers['Authorization'], 'Bearer secret');
        expect(
          requests.last.headers['Content-Type'],
          contains('application/json'),
        );
        expect(jsonDecode(requests.last.body), {'format': 'studyboard-sync'});

        final emptyClient = MockClient((_) async => http.Response('', 404));
        final empty = HttpSyncRemote(
          baseUrl: 'https://sync.example',
          client: emptyClient,
        );
        expect(await empty.fetch(), isNull);
        expect(await empty.ping(), isFalse);
      },
    );

    test('maps HTTP and transport failures', () async {
      Future<SyncErrorKind> kindFor(MockClient client) async {
        final remote = HttpSyncRemote(
          baseUrl: 'https://sync.example',
          client: client,
        );
        try {
          await remote.fetch();
          fail('expected SyncException');
        } on SyncException catch (error) {
          return error.kind;
        }
      }

      expect(
        await kindFor(MockClient((_) async => http.Response('', 401))),
        SyncErrorKind.unauthorized,
      );
      expect(
        await kindFor(MockClient((_) async => http.Response('', 503))),
        SyncErrorKind.server,
      );
      expect(
        await kindFor(MockClient((_) async => http.Response('not json', 200))),
        SyncErrorKind.invalidResponse,
      );
      expect(
        await kindFor(MockClient((_) async => throw Exception('offline'))),
        SyncErrorKind.network,
      );

      final invalid = HttpSyncRemote(
        baseUrl: 'ftp://example',
        client: MockClient((_) async => http.Response('', 200)),
      );
      await expectLater(
        invalid.fetch(),
        throwsA(
          isA<SyncException>().having(
            (e) => e.kind,
            'kind',
            SyncErrorKind.notConfigured,
          ),
        ),
      );

      Future<SyncErrorKind> kindForUrl(String baseUrl) async {
        final remote = HttpSyncRemote(
          baseUrl: baseUrl,
          token: 'secret',
          client: MockClient((_) async => http.Response('', 200)),
        );
        try {
          await remote.fetch();
          fail('expected SyncException');
        } on SyncException catch (error) {
          return error.kind;
        }
      }

      // Plain HTTP to a remote host would expose the bearer token.
      expect(
        await kindForUrl('http://sync.example/studyboard'),
        SyncErrorKind.insecureUrl,
      );
      expect(
        await kindForUrl('http://192.168.1.20:8787/studyboard'),
        SyncErrorKind.insecureUrl,
      );
    });

    test('allows plain HTTP for a local sync server', () async {
      late Uri captured;
      final remote = HttpSyncRemote(
        baseUrl: 'http://127.0.0.1:8787/studyboard',
        token: 'local-token',
        client: MockClient((request) async {
          captured = request.url;
          return http.Response('{"format":"studyboard-sync"}', 200);
        }),
      );
      final snapshot = await remote.fetch();
      expect(captured.toString(), 'http://127.0.0.1:8787/studyboard');
      expect(snapshot?['format'], 'studyboard-sync');
    });
  });
}
