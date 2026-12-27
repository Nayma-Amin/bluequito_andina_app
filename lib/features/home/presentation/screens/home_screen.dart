import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/search_field.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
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
    final isGuest = ref.watch(isGuestProvider);
    final featured = ref.watch(featuredProductsProvider);

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(bottom: BottomNavBar.spaceBelow(context)),
        children: [
          Stack(
            children: [
              CoverPhoto(
                curve: CoverCurve(edge: topInset + 94, lowest: topInset + 138),
              ),
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Center(child: LogoRibbon()),
              ),
              Positioned(
                right: 18,
                top: topInset + 6,
                child: RoundIconButton(
                  icon: AssetConst.bell,
                  label: 'Notificaciones',
                  background: Colors.white,
                  onTap: () => context.push(Routes.notifications),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: Text(
              isGuest
                  ? 'Hola. ¿Qué necesitas?'
                  : 'Hola, ${user.firstName}. ¿Qué necesitas?',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title.copyWith(fontSize: 21),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: SearchField(
              hint: 'Buscar productos',
              onTap: () => context.go(Routes.productList),
            ),
          ),
          const SizedBox(height: 14),
          OfferBanner(
            onTap: () => context.push(Routes.productDetail('corazon-saludable')),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 6, 4),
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
    );
  }
}
