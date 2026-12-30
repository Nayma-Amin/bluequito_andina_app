import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/common/paged_list.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';

/// The customer's own notices in the andina API.
class NotificationRepository {
  const NotificationRepository(this._api);

  final NetworkCaller _api;

  /// Newest first.
  Future<ListPage<AppNotification>> list(int page) async {
    final response = await _api.getRequest(
      AppUrls.notifications,
      query: {'page': '$page'},
    );
    final items = [
      for (final json in response.data as List)
        AppNotification.fromJson(json as Map<String, dynamic>),
    ];
    return (items: items, total: response.total ?? items.length);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(networkCallerProvider)),
);
