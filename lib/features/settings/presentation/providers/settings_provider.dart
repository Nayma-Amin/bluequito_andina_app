import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/settings/data/settings_repository.dart';
import 'package:bluequito_andina_app/features/settings/model/store_settings.dart';

final settingsProvider = FutureProvider<StoreSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).get(),
);
