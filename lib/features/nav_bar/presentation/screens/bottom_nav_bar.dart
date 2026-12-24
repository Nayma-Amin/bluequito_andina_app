import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/nav_bar/model/nav_bar_item.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/widgets/nav_bar_item_widget.dart';

/// Tab shell with the floating bottom navigation.
class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  final Widget child;
  final String currentLocation;

  static const List<NavBarItem> _items = [
    NavBarItem(
      label: 'Inicio',
      route: Routes.home,
      iconPath: AssetConst.navHome,
    ),
    NavBarItem(
      label: 'Categorías',
      route: Routes.categories,
      iconPath: AssetConst.navCategories,
    ),
    NavBarItem(
      label: 'Carrito',
      route: Routes.cart,
      iconPath: AssetConst.navCart,
      isFullScreen: true,
    ),
    NavBarItem(
      label: 'Pedidos',
      route: Routes.orders,
      iconPath: AssetConst.navOrders,
    ),
    NavBarItem(
      label: 'Perfil',
      route: Routes.profile,
      iconPath: AssetConst.navProfile,
    ),
  ];

  static const double _barHeight = 72;

  /// Bottom padding for scrolling content, so nothing stays under the bar.
  /// The shell's Scaffold (extendBody) reports the bar height as padding.
  static double spaceBelow(BuildContext context) =>
      math.max(_barHeight + 16, MediaQuery.paddingOf(context).bottom) + 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartUnits = ref.watch(cartProvider).units;
    final bottomPadding = math.max(
      14.0,
      MediaQuery.viewPaddingOf(context).bottom,
    );

    return Scaffold(
      extendBody: true,
      // The bar stays behind the keyboard instead of jumping above it.
      resizeToAvoidBottomInset: false,
      body: child,
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, bottomPadding),
        child: Container(
          height: _barHeight,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.shadow,
                offset: Offset(0, 10),
                blurRadius: 30,
              ),
            ],
          ),
          child: Row(
            children: [
              for (final item in _items)
                NavBarItemWidget(
                  item: item,
                  isActive: currentLocation.startsWith(item.route),
                  badge: item.route == Routes.cart ? cartUnits : 0,
                  onTap: () => item.isFullScreen
                      ? context.push(item.route)
                      : context.go(item.route),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
