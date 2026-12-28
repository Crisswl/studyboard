import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/preferences/app_preferences.dart';

/// Optional self-hosted sync configuration. Empty by default; nothing is sent
/// anywhere until the user configures a server and triggers a sync.
@immutable
class SyncSettings {
  const SyncSettings({this.serverUrl = '', this.token = '', this.lastSyncedAt});

  final String serverUrl;
  final String token;
  final DateTime? lastSyncedAt;

  bool get isConfigured => serverUrl.trim().isNotEmpty;

  SyncSettings copyWith({
    String? serverUrl,
    String? token,
    DateTime? lastSyncedAt,
    bool clearLastSynced = false,
  }) {
    return SyncSettings(
      serverUrl: serverUrl ?? this.serverUrl,
      token: token ?? this.token,
      lastSyncedAt: clearLastSynced
          ? null
          : (lastSyncedAt ?? this.lastSyncedAt),
    );
  }
}

final syncSettingsProvider =
    NotifierProvider<SyncSettingsController, SyncSettings>(
      SyncSettingsController.new,
    );

class SyncSettingsController extends Notifier<SyncSettings> {
  static const serverUrlKey = 'sync.serverUrl';
  static const tokenKey = 'sync.token';
  static const lastSyncedAtKey = 'sync.lastSyncedAt';

  @override
  SyncSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final lastMs = prefs.getInt(lastSyncedAtKey);
    return SyncSettings(
      serverUrl: prefs.getString(serverUrlKey) ?? '',
      token: prefs.getString(tokenKey) ?? '',
      lastSyncedAt: lastMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastMs, isUtc: true),
    );
  }

  Future<void> saveConfig({
    required String serverUrl,
    required String token,
  }) async {
    final normalizedUrl = serverUrl.trim();
    final normalizedToken = token.trim();
    state = state.copyWith(serverUrl: normalizedUrl, token: normalizedToken);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(serverUrlKey, normalizedUrl);
    await prefs.setString(tokenKey, normalizedToken);
  }

  Future<void> setLastSynced(DateTime at) async {
    final utc = at.toUtc();
    state = state.copyWith(lastSyncedAt: utc);
    await ref
        .read(sharedPreferencesProvider)
        .setInt(lastSyncedAtKey, utc.millisecondsSinceEpoch);
  }

  Future<void> clearConfig() async {
    state = const SyncSettings();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(serverUrlKey);
    await prefs.remove(tokenKey);
    await prefs.remove(lastSyncedAtKey);
  }
}
