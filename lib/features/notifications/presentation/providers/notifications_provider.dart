import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/core/common/paged_list.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/notifications/data/notification_repository.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';

/// The customer's notices, newest first. Starts again when somebody logs in or
/// out. A visitor has none.
final notificationsProvider =
    StateNotifierProvider<
      PagedNotifier<AppNotification>,
      AsyncValue<List<AppNotification>>
    >((ref) {
      final userId = ref.watch(authProvider.select((user) => user?.id));
      final repository = ref.watch(notificationRepositoryProvider);
      return PagedNotifier(
        loadPage: userId == null
            ? (_) async => (items: const <AppNotification>[], total: 0)
            : repository.list,
        idOf: (notification) => notification.id,
      );
    });
