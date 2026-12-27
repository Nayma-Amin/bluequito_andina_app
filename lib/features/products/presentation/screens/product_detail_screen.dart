import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/price_tag.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/common/quantity_stepper.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';

/// Screen 5. Product detail.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _quantity = 1;
  int _photo = 0;

  void _addToCart(Product product) {
    ref.read(cartProvider.notifier).add(product, quantity: _quantity);
    ToastManager.show('${product.name} está en tu carrito');
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productProvider(widget.productId));
    if (product == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const CustomAppBar(title: 'Producto'),
              Expanded(
                child: Center(
                  child: Text(
                    'Este producto ya no está disponible.',
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );
    final heroHeight = math.max(
      350.0,
      MediaQuery.sizeOf(context).height * .48,
    );

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(
                    // The product stands a little below the gold curve.
                    height: heroHeight + 16,
                    child: Stack(
                      children: [
                        CoverPhoto(
                          curve: CoverCurve(
                            edge: heroHeight - 78,
                            lowest: heroHeight - 16,
                          ),
                          thickness: 16,
                          alignment: const Alignment(0, -.1),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: heroHeight * .76,
                          child: PageView(
                            onPageChanged: (i) => setState(() => _photo = i),
                            children: [
                              for (final image in product.images)
                                Center(
                                  child: ProductImage(
                                    image,
                                    height: heroHeight * .76,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          top: topInset + 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RoundIconButton(
                                icon: AssetConst.back,
                                label: 'Volver',
                                background: Colors.white,
                                onTap: () => goBack(context),
                              ),
                              RoundIconButton(
                                icon: AssetConst.navCart,
                                label: 'Ver carrito',
                                background: Colors.white,
                                onTap: () => context.push(Routes.cart),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (product.images.length > 1)
                    _PhotoDots(count: product.images.length, current: _photo),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: AppTextStyles.headline),
                        const SizedBox(height: 4),
                        Text(
                          '${product.category.label}, ${product.presentation}',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _Price(product: product),
                            ),
                            if (product.isAvailable)
                              QuantityStepper(
                                quantity: _quantity,
                                onChanged: (value) =>
                                    setState(() => _quantity = value),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          product.description,
                          style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
            child: Row(
              children: [
                const RoundIconButton(
                  icon: AssetConst.chat,
                  label: 'Preguntar por WhatsApp',
                  size: 56,
                  iconSize: 25,
                  onTap: ToastManager.whatsAppPending,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: product.isAvailable
                        ? 'Agregar al carrito'
                        : 'Agotado',
                    onTap: product.isAvailable
                        ? () => _addToCart(product)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows which photo is open. The customer swipes to see the others.
class _PhotoDots extends StatelessWidget {
  const _PhotoDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Foto ${current + 1} de $count',
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: i == current ? 22 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == current ? AppTheme.gold : AppTheme.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Code and price, with the price before the offer when there is one.
class _Price extends StatelessWidget {
  const _Price({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final oldPrice = product.oldPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: PriceTag(
            price: product.price,
            code: product.code,
            fontSize: 19,
          ),
        ),
        if (oldPrice != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text.rich(
              TextSpan(
                text: 'Antes ',
                children: [
                  TextSpan(
                    text: Formatters.price(oldPrice),
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
              style: AppTextStyles.bodySmall,
            ),
          ),
      ],
    );
  }
}
