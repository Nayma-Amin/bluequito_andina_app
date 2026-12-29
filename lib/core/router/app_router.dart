import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/features/auth/screens/recover_password_screen.dart';
import 'package:bluequito_andina_app/features/auth/screens/welcome_screen.dart';
import 'package:bluequito_andina_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:bluequito_andina_app/features/home/presentation/screens/home_screen.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:bluequito_andina_app/features/orders/presentation/screens/order_history_screen.dart';
import 'package:bluequito_andina_app/features/orders/presentation/screens/order_status_screen.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/presentation/screens/categories_screen.dart';
import 'package:bluequito_andina_app/features/products/presentation/screens/product_detail_screen.dart';
import 'package:bluequito_andina_app/features/products/presentation/screens/product_list_screen.dart';
import 'package:bluequito_andina_app/features/profile/model/legal_document.dart';
import 'package:bluequito_andina_app/features/profile/presentation/screens/legal_screen.dart';
import 'package:bluequito_andina_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:bluequito_andina_app/features/splash/presentation/screens/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (_, state) {
          final next = state.uri.queryParameters['next'];
          final screen = WelcomeScreen(
            next: next,
            startOnRegister: state.uri.queryParameters['register'] == '1',
            fromSplash: state.extra == Routes.splash,
          );
          if (next != null) {
            return MaterialPage(key: state.pageKey, child: screen);
          }
          // Welcome starts looking like the splash screen, so this short fade
          // isn't seen. Its own animation comes next.
          return CustomTransitionPage(
            key: state.pageKey,
            child: screen,
            transitionDuration: WelcomeScreen.fadeTime,
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          );
        },
      ),
      GoRoute(
        path: Routes.recover,
        builder: (_, _) => const RecoverPasswordScreen(),
      ),
      GoRoute(
        path: '${Routes.product}/:id',
        builder: (_, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
          preview: switch (state.extra) {
            final Product product => product,
            _ => null,
          },
        ),
      ),
      GoRoute(path: Routes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(path: Routes.checkout, builder: (_, _) => const CheckoutScreen()),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.terms,
        builder: (_, _) => const LegalScreen(document: LegalDocument.terms),
      ),
      GoRoute(
        path: Routes.privacy,
        builder: (_, _) => const LegalScreen(document: LegalDocument.privacy),
      ),
      ShellRoute(
        navigatorKey: GlobalKey<NavigatorState>(),
        builder: (context, state, child) {
          return BottomNavBar(
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: Routes.home,
            pageBuilder: (_, _) => const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: Routes.categories,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: CategoriesScreen()),
            routes: [
              GoRoute(
                path: 'list',
                builder: (_, state) => ProductListScreen(
                  key: ValueKey(state.uri.toString()),
                  initialCategoryId: state.uri.queryParameters['category'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: Routes.orders,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: OrderHistoryScreen()),
            routes: [
              GoRoute(
                path: ':number',
                builder: (_, state) =>
                    OrderStatusScreen(number: state.pathParameters['number']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.profile,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
    ],
  );
});
