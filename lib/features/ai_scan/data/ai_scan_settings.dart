import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/preferences/app_preferences.dart';

/// User-provided AI scanning configuration. The API key is stored locally in
/// preferences and only sent to [endpoint].
@immutable
class AiScanSettings {
  const AiScanSettings({
    this.endpoint = defaultEndpoint,
    this.model = defaultModel,
    this.apiKey = '',
  });

  static const defaultEndpoint = 'https://api.openai.com/v1';
  static const defaultModel = 'gpt-4o-mini';

  final String endpoint;
  final String model;
  final String apiKey;

  bool get isConfigured => apiKey.trim().isNotEmpty;

  AiScanSettings copyWith({String? endpoint, String? model, String? apiKey}) {
    return AiScanSettings(
      endpoint: endpoint ?? this.endpoint,
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
    );
  }
}

final aiScanSettingsProvider =
    NotifierProvider<AiScanSettingsController, AiScanSettings>(
      AiScanSettingsController.new,
    );

class AiScanSettingsController extends Notifier<AiScanSettings> {
  static const endpointKey = 'scan.endpoint';
  static const modelKey = 'scan.model';
  static const apiKeyKey = 'scan.apiKey';

  @override
  AiScanSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AiScanSettings(
      endpoint: prefs.getString(endpointKey) ?? AiScanSettings.defaultEndpoint,
      model: prefs.getString(modelKey) ?? AiScanSettings.defaultModel,
      apiKey: prefs.getString(apiKeyKey) ?? '',
    );
  }

  Future<void> saveConfig({
    required String endpoint,
    required String model,
    required String apiKey,
  }) async {
    final normalizedEndpoint = endpoint.trim().isEmpty
        ? AiScanSettings.defaultEndpoint
        : endpoint.trim();
    final normalizedModel = model.trim().isEmpty
        ? AiScanSettings.defaultModel
        : model.trim();
    final normalizedKey = apiKey.trim();
    state = state.copyWith(
      endpoint: normalizedEndpoint,
      model: normalizedModel,
      apiKey: normalizedKey,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(endpointKey, normalizedEndpoint);
    await prefs.setString(modelKey, normalizedModel);
    await prefs.setString(apiKeyKey, normalizedKey);
  }

  Future<void> clearApiKey() async {
    state = state.copyWith(apiKey: '');
    await ref.read(sharedPreferencesProvider).remove(apiKeyKey);
  }
}
