import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/discount_badge.dart';
import 'package:bluequito_andina_app/core/common/price_tag.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/common/pull_to_refresh.dart';
import 'package:bluequito_andina_app/core/common/quantity_stepper.dart';
import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/add_to_cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/cart_panel.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/photo_thumbs.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_texts.dart';
import 'package:bluequito_andina_app/features/settings/presentation/open_whatsapp.dart';

/// Screen 5. Product detail.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId, this.preview});

  final String productId;

  /// What the list already knew, shown until the product is loaded.
  final Product? preview;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final _photos = PageController();
  int _quantity = 1;
  int _photo = 0;
  bool _isAdding = false;

  void _showPhoto(int index) => _photos.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _photos.dispose();
    super.dispose();
  }

  Future<void> _add(Product product, int quantity) async {
    setState(() => _isAdding = true);
    await addAndShowCart(context, ref, product, quantity: quantity);
    if (mounted) setState(() => _isAdding = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = productProvider(widget.productId);
    final state = ref.watch(provider);
    final error = state.isLoading ? null : state.error;
    final isGone = error is ApiException && error.code == 'NOT_FOUND';
    // Once it was loaded, it stays when loading it again fails
    if (error != null && (isGone || !state.hasValue)) {
      return _WithoutProduct(
        child: isGone
            ? StatusMessage(
                title: 'Este producto ya no está disponible',
                message: 'Mira los demás productos de andina.',
                actionLabel: 'Ver todos',
                onAction: () => context.go(Routes.productList),
              )
            : StatusMessage.error(
                error,
                onRetry: () => ref.invalidate(provider),
              ),
      );
    }
    final product = state.value ?? widget.preview;
    if (product == null) return const _WithoutProduct(child: _Loading());

    final images = product.images.isEmpty ? [null] : product.images;
    // The stock can be lower than when they chose the quantity
    final quantity = math.min(_quantity, math.max(1, product.stock));
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );
    final heroHeight = math.max(350.0, MediaQuery.sizeOf(context).height * .48);

    return Scaffold(
      body: RefreshOnReturn(
        onReturn: () => refreshOnReturn(ref, provider),
        child: Column(
          children: [
            Expanded(
              child: PullToRefresh(
                edgeOffset: topInset,
                onRefresh: () => ref.refresh(provider.future),
                child: SingleChildScrollView(
                  physics: PullToRefresh.physics,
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
                                controller: _photos,
                                onPageChanged: (i) =>
                                    setState(() => _photo = i),
                                children: [
                                  for (final image in images)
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    onTap: () => showCartPanel(context, ref),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (product.images.length > 1)
                        PhotoThumbs(
                          images: product.images,
                          current: _photo,
                          onTap: _showPhoto,
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: AppTextStyles.headline),
                            const SizedBox(height: 4),
                            Text(
                              '${product.category.name}, ${product.presentation}',
                              style: AppTextStyles.bodyMedium,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: _Price(product: product)),
                                if (product.isAvailable)
                                  QuantityStepper(
                                    quantity: quantity,
                                    max: product.stock,
                                    onChanged: (value) =>
                                        setState(() => _quantity = value),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            ProductTexts(product: product),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: AssetConst.chat,
                    label: 'Preguntar por WhatsApp',
                    size: 56,
                    iconSize: 25,
                    onTap: () => openWhatsApp(
                      context,
                      ref,
                      message:
                          'Hola, quiero preguntar por ${product.fullName}.',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: product.isAvailable
                          ? 'Agregar al carrito'
                          : 'Agotado',
                      onTap: product.isAvailable
                          ? () => _add(product, quantity)
                          : null,
                      isLoading: _isAdding,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page while there is nothing to show yet, or when it can't be shown.
class _WithoutProduct extends StatelessWidget {
  const _WithoutProduct({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(title: 'Producto'),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, 14, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LoadingShape(height: 300),
          SizedBox(height: 22),
          LoadingShape(width: 220, height: 28, radius: 10),
          SizedBox(height: 14),
          LoadingShape(height: 90),
        ],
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
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DiscountBadge(percent: product.discount),
                Text.rich(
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
              ],
            ),
          ),
      ],
    );
  }
}
