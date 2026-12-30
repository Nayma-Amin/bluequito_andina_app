import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';

class HomeRepository {
  const HomeRepository(this._api);

  final NetworkCaller _api;

  Future<HomeContent> get() async {
    final response = await _api.getRequest(
      AppUrls.home,
      query: const {'channel': 'app'},
    );
    return HomeContent.fromJson(response.data as Map<String, dynamic>);
  }
}

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(ref.watch(networkCallerProvider)),
);
