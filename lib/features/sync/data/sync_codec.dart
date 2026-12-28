import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'sync_remote.dart';

/// Result of merging a remote snapshot into the local database.
class SyncMergeResult {
  const SyncMergeResult({
    required this.downloaded,
    required this.uploaded,
    required this.totalRows,
  });

  /// Remote rows that were newer than the local copy (or missing locally).
  final int downloaded;

  /// Local rows that were newer than the remote copy (or missing remotely).
  final int uploaded;

  /// Total rows across all synced tables after the merge.
  final int totalRows;
}

/// Serializes the full local database to JSON and merges remote snapshots with
/// a per-row last-write-wins policy keyed by `id` and `updated_at`.
class SyncCodec {
  SyncCodec(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const format = 'studyboard-sync';
  static const formatVersion = 1;

  /// Tables in foreign-key dependency order. Every table has an `id` primary
  /// key and an `updated_at` column.
  static const tableNames = <String>[
    'academic_periods',
    'subjects',
    'class_blocks',
    'schedule_exceptions',
    'assessments',
    'reminders',
    'attendance_records',
    'focus_sessions',
    'period_breaks',
    'notes',
    'attachments',
    'study_groups',
    'study_group_members',
  ];

  static const _blobColumns = <String, Set<String>>{
    'attachments': {'data'},
  };

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<Map<String, dynamic>> exportSnapshot() async {
    final tables = <String, dynamic>{};
    for (final table in tableNames) {
      tables[table] = await _readTable(table);
    }
    return {
      'format': format,
      'version': formatVersion,
      'exportedAt': _now().toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  /// Merges [remote] into the local database and returns how many rows moved in
  /// each direction. When [remote] is `null`, local rows are simply counted as
  /// pending upload.
  Future<SyncMergeResult> merge(Map<String, dynamic>? remote) async {
    final remoteTables = _validateSnapshot(remote);
    var downloaded = 0;
    var uploaded = 0;
    var totalRows = 0;

    await _db.transaction(() async {
      for (final table in tableNames) {
        final localRows = await _readTable(table);
        final remoteRows =
            remoteTables[table] ?? const <Map<String, dynamic>>[];
        final localById = <String, Map<String, dynamic>>{
          for (final row in localRows) row['id'] as String: row,
        };
        final remoteById = <String, Map<String, dynamic>>{
          for (final row in remoteRows) row['id'] as String: row,
        };

        for (final local in localRows) {
          final id = local['id'] as String;
          final remoteRow = remoteById[id];
          if (remoteRow == null || _updatedAt(local) > _updatedAt(remoteRow)) {
            uploaded += 1;
          }
        }

        final merged = <String, Map<String, dynamic>>{
          for (final entry in localById.entries)
            entry.key: Map<String, dynamic>.from(entry.value),
        };
        for (final remoteRow in remoteRows) {
          final id = remoteRow['id'] as String;
          final local = localById[id];
          if (local == null || _updatedAt(remoteRow) > _updatedAt(local)) {
            merged[id] = Map<String, dynamic>.from(remoteRow);
            downloaded += 1;
          }
        }

        if (table == 'academic_periods') {
          _resolveActivePeriod(merged);
          // Free the partial unique index before re-inserting active flags.
          await _db.customStatement(
            'UPDATE "academic_periods" SET "is_active" = 0',
          );
        }

        final rows = merged.values.toList(growable: false);
        totalRows += rows.length;
        if (rows.isEmpty) continue;
        await _writeTable(table, rows);
      }
    });

    return SyncMergeResult(
      downloaded: downloaded,
      uploaded: uploaded,
      totalRows: totalRows,
    );
  }

  Map<String, List<Map<String, dynamic>>> _validateSnapshot(
    Map<String, dynamic>? remote,
  ) {
    if (remote == null) return const {};
    if (remote['format'] != format) {
      throw const SyncException(SyncErrorKind.format, details: 'format');
    }
    final version = remote['version'];
    if (version is! int || version < 1) {
      throw const SyncException(SyncErrorKind.format, details: 'version');
    }
    if (version > formatVersion) {
      throw SyncException(
        SyncErrorKind.unsupportedVersion,
        details: '$version',
      );
    }
    final rawTables = remote['tables'];
    if (rawTables is! Map) {
      throw const SyncException(SyncErrorKind.format, details: 'tables');
    }
    final result = <String, List<Map<String, dynamic>>>{};
    for (final table in tableNames) {
      final rawRows = rawTables[table];
      if (rawRows == null) {
        result[table] = const [];
        continue;
      }
      if (rawRows is! List) {
        throw SyncException(SyncErrorKind.format, details: 'table $table');
      }
      final rows = <Map<String, dynamic>>[];
      for (final raw in rawRows) {
        if (raw is! Map) {
          throw SyncException(SyncErrorKind.format, details: 'row $table');
        }
        final row = Map<String, dynamic>.from(raw);
        if (row['id'] is! String ||
            row['id'] == '' ||
            row['updated_at'] is! num) {
          throw SyncException(SyncErrorKind.format, details: 'row $table');
        }
        rows.add(row);
      }
      result[table] = rows;
    }
    return result;
  }

  int _updatedAt(Map<String, dynamic> row) =>
      (row['updated_at'] as num).toInt();

  void _resolveActivePeriod(Map<String, Map<String, dynamic>> rows) {
    final active = rows.values
        .where((row) => _isTruthy(row['is_active']))
        .toList();
    if (active.length <= 1) return;
    active.sort((a, b) {
      final byUpdated = _updatedAt(b).compareTo(_updatedAt(a));
      if (byUpdated != 0) return byUpdated;
      return (b['id'] as String).compareTo(a['id'] as String);
    });
    final winner = active.first;
    final maxUpdated = active.map(_updatedAt).reduce((a, b) => a > b ? a : b);
    final stamp = maxUpdated + 1;
    for (final row in rows.values) {
      if (!_isTruthy(row['is_active'])) continue;
      row['is_active'] = identical(row, winner) ? 1 : 0;
      row['updated_at'] = stamp;
    }
  }

  bool _isTruthy(Object? value) => value == true || value == 1;

  Future<List<Map<String, dynamic>>> _readTable(String table) async {
    final rows = await _db
        .customSelect('SELECT * FROM "$table" ORDER BY "id"')
        .get();
    return rows.map((row) => _encodeRow(table, row.data)).toList();
  }

  Map<String, dynamic> _encodeRow(String table, Map<String, dynamic> data) {
    final blobs = _blobColumns[table] ?? const <String>{};
    final encoded = <String, dynamic>{};
    for (final entry in data.entries) {
      final value = entry.value;
      if (blobs.contains(entry.key) && value != null) {
        if (value is Uint8List) {
          encoded[entry.key] = base64Encode(value);
        } else if (value is List<int>) {
          encoded[entry.key] = base64Encode(value);
        } else {
          encoded[entry.key] = value;
        }
      } else if (value is bool) {
        encoded[entry.key] = value ? 1 : 0;
      } else {
        encoded[entry.key] = value;
      }
    }
    return encoded;
  }

  Future<void> _writeTable(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    final info = _db.allTables.firstWhere(
      (item) => item.actualTableName == table,
    );
    final columns = info.$columns.map((column) => column.$name).toList();
    final quotedColumns = columns.map((name) => '"$name"').join(', ');
    final placeholders = List.filled(columns.length, '?').join(', ');
    final updates = columns
        .where((name) => name != 'id')
        .map((name) => '"$name" = excluded."$name"')
        .join(', ');
    final sql =
        'INSERT INTO "$table" ($quotedColumns) VALUES ($placeholders) '
        'ON CONFLICT("id") DO UPDATE SET $updates';
    final blobs = _blobColumns[table] ?? const <String>{};
    for (final row in rows) {
      final args = <Object?>[];
      for (final column in columns) {
        args.add(
          _toSqlValue(column, row[column], isBlob: blobs.contains(column)),
        );
      }
      await _db.customStatement(sql, args);
    }
  }

  Object? _toSqlValue(String column, Object? value, {required bool isBlob}) {
    if (value == null) return null;
    if (isBlob) {
      if (value is Uint8List) return value;
      if (value is String) return base64Decode(value);
      if (value is List<int>) return Uint8List.fromList(value);
      return value;
    }
    if (value is bool) return value ? 1 : 0;
    if (value is num) return value;
    if (value is String) return value;
    return value;
  }
}
