import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/sync_remote.dart';
import '../../domain/sync_service.dart';

/// Builds a remote client from the current sync settings. Tests override this
/// with an in-memory fake.
final syncRemoteFactoryProvider = Provider<SyncRemoteFactory>((ref) {
  return (settings) =>
      HttpSyncRemote(baseUrl: settings.serverUrl, token: settings.token);
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.watch(databaseProvider),
    ref.watch(syncRemoteFactoryProvider),
  );
});
