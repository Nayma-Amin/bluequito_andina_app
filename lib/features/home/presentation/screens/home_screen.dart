import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/search_field.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/home/presentation/widgets/offer_banner.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_grid.dart';

/// Screen 2. Home with the weekly offer and featured products.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final featured = ref.watch(featuredProductsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(
            top: 10,
            bottom: BottomNavBar.spaceBelow(context),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola, ${user.firstName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium,
                        ),
                        Text(
                          '¿Qué necesitas hoy?',
                          style: AppTextStyles.headline,
                        ),
                      ],
                    ),
                  ),
                  RoundIconButton(
                    icon: AssetConst.bell,
                    label: 'Notificaciones',
                    onTap: () => ToastManager.show('No tienes avisos nuevos'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: SearchField(
                hint: 'Buscar productos',
                onTap: () => context.go(Routes.productList),
              ),
            ),
            const SizedBox(height: 12),
            OfferBanner(
              onTap: () => context.push(Routes.productDetail('super-energia')),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 10, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Destacados', style: AppTextStyles.section),
                  ),
                  TextButton(
                    onPressed: () => context.go(Routes.productList),
                    child: Text('Ver todos', style: AppTextStyles.link),
                  ),
                ],
              ),
            ),
            ProductGrid(products: featured),
          ],
        ),
      ),
    );
  }
}
