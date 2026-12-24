import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/price_text.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/common/quantity_stepper.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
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
      360.0,
      MediaQuery.sizeOf(context).height * .54,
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
                    height: heroHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: MountainBackground(
                            sky: AppTheme.teal,
                            sun: Sun(x: .5, y: heroHeight * .46, radius: 118),
                            layers: [
                              RidgeLayer(
                                top: heroHeight * .26,
                                amplitude: 170,
                                color: const Color(0xFF3DC6D6),
                                facetColor: const Color(0xFF55CFDD),
                              ),
                              RidgeLayer(
                                top: heroHeight * .45,
                                amplitude: 140,
                                color: AppTheme.deepTeal,
                                shape: RidgeShape.hills,
                              ),
                              RidgeLayer(
                                top: heroHeight * .64,
                                amplitude: 110,
                                color: AppTheme.navy,
                                shape: RidgeShape.foothills,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 40,
                          child: Center(
                            child: ProductImage(
                              product.image,
                              height: heroHeight - topInset - 90,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          top: topInset + 8,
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
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -1,
                          child: Container(
                            height: 30,
                            decoration: const BoxDecoration(
                              color: AppTheme.background,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(36),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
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
                              child: PriceText(
                                price: product.price,
                                oldPrice: product.oldPrice,
                                style: AppTextStyles.display,
                              ),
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
                  size: 58,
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
