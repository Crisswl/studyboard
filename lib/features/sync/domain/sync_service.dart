import '../../../core/database/app_database.dart';
import '../data/sync_codec.dart';
import '../data/sync_remote.dart';
import '../data/sync_settings.dart';

typedef SyncRemoteFactory = SyncRemote Function(SyncSettings settings);

class SyncResult {
  const SyncResult({
    required this.remoteExisted,
    required this.downloaded,
    required this.uploaded,
    required this.totalRows,
  });

  final bool remoteExisted;
  final int downloaded;
  final int uploaded;
  final int totalRows;
}

/// Runs a full two-way sync: fetch remote snapshot, merge it locally with
/// last-write-wins, then push the merged snapshot back to the server.
class SyncService {
  SyncService(this._db, this._remoteFactory);

  final AppDatabase _db;
  final SyncRemoteFactory _remoteFactory;

  Future<SyncResult> sync(SyncSettings settings) async {
    final remote = _remoteFactory(settings);
    final remoteSnapshot = await remote.fetch();
    final codec = SyncCodec(_db);
    SyncMergeResult merge;
    try {
      merge = await codec.merge(remoteSnapshot);
    } on SyncException {
      rethrow;
    } catch (error) {
      throw SyncException(SyncErrorKind.local, details: '$error');
    }
    final snapshot = await codec.exportSnapshot();
    await remote.push(snapshot);
    return SyncResult(
      remoteExisted: remoteSnapshot != null,
      downloaded: merge.downloaded,
      uploaded: merge.uploaded,
      totalRows: merge.totalRows,
    );
  }

  /// Checks that the server is reachable and reports whether it already has a
  /// snapshot. Does not modify local or remote data.
  Future<bool> probe(SyncSettings settings) async {
    final remote = _remoteFactory(settings);
    return remote.ping();
  }
}
