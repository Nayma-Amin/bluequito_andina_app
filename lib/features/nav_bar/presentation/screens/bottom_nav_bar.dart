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

/// Tab shell with the bottom navigation.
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

  static const double _barHeight = 66;

  /// Bottom padding for scrolling content, so nothing stays under the bar.
  /// The shell's Scaffold (extendBody) reports the bar height as padding.
  static double spaceBelow(BuildContext context) =>
      math.max(_barHeight, MediaQuery.paddingOf(context).bottom) + 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartUnits = ref.watch(cartProvider).units;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      // The bar stays behind the keyboard instead of jumping above it.
      resizeToAvoidBottomInset: false,
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.outline)),
        ),
        child: Container(
          height: _barHeight + bottomPadding,
          padding: EdgeInsets.fromLTRB(8, 0, 8, bottomPadding),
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
