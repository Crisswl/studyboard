import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/focus_repository.dart';
import '../domain/focus_session.dart';

class FocusRepositoryImpl implements FocusRepository {
  FocusRepositoryImpl(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  @override
  Stream<List<FocusSession>> watchAll() {
    final query = _db.select(_db.focusSessions)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
      ..limit(500);
    return query.watch().map((rows) => rows.map(_map).toList(growable: false));
  }

  @override
  Future<void> recordSession({
    required DateTime startedAt,
    required DateTime endedAt,
    required int durationSeconds,
    String? subjectId,
  }) async {
    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    await _db
        .into(_db.focusSessions)
        .insert(
          FocusSessionsCompanion.insert(
            id: _uuid.v7(),
            subjectId: Value(subjectId),
            startedAt: startedAt.toUtc().millisecondsSinceEpoch,
            endedAt: endedAt.toUtc().millisecondsSinceEpoch,
            durationSeconds: durationSeconds,
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
  }

  FocusSession _map(FocusSessionRow row) {
    return FocusSession(
      id: row.id,
      subjectId: row.subjectId,
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        row.startedAt,
        isUtc: true,
      ).toLocal(),
      endedAt: DateTime.fromMillisecondsSinceEpoch(
        row.endedAt,
        isUtc: true,
      ).toLocal(),
      durationSeconds: row.durationSeconds,
    );
  }
}
