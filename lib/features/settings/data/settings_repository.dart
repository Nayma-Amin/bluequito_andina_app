import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/settings/model/store_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._api);

  final NetworkCaller _api;

  Future<StoreSettings> get() async {
    final response = await _api.getRequest(AppUrls.settings);
    return StoreSettings.fromJson(response.data as Map<String, dynamic>);
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(networkCallerProvider)),
);
