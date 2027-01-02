import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/pull_to_refresh.dart';
import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/search_field.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';
import 'package:bluequito_andina_app/features/home/presentation/providers/home_provider.dart';
import 'package:bluequito_andina_app/features/home/presentation/widgets/banner_carousel.dart';
import 'package:bluequito_andina_app/features/home/presentation/widgets/offer_banner.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_grid.dart';

/// Screen 2. Home with the active banners and the featured products.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    refreshOnOpen(ref, homeProvider);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: RefreshOnReturn(
        onReturn: () => refreshOnReturn(ref, homeProvider),
        child: PullToRefresh(
          edgeOffset: topInset,
          onRefresh: () => ref.refresh(homeProvider.future),
          child: ListView(
            physics: PullToRefresh.physics,
            padding: EdgeInsets.only(bottom: BottomNavBar.spaceBelow(context)),
            children: [
              Stack(
                children: [
                  CoverPhoto(
                    curve: CoverCurve(
                      edge: topInset + 94,
                      lowest: topInset + 138,
                    ),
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
                  user == null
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
              AsyncContent(
                state: ref.watch(homeProvider),
                onRetry: () => ref.invalidate(homeProvider),
                loading: const _LoadingHome(),
                builder: (content) => _Content(content: content),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.content});

  final HomeContent content;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (content.banners.isNotEmpty)
          BannerCarousel(
            banners: content.banners,
            onTap: (banner) => context.push(
              Routes.productDetail(banner.product.id),
              extra: banner.product,
            ),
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
        ProductGrid(products: content.featured),
      ],
    );
  }
}

class _LoadingHome extends StatelessWidget {
  const _LoadingHome();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: LoadingShape(height: OfferBanner.height),
        ),
        SizedBox(height: 28),
        LoadingProducts(),
      ],
    );
  }
}
