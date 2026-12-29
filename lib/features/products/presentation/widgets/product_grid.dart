import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_card.dart';

/// Two columns of equal cards.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < ProductRow.countFor(products); row++)
          ProductRow(products: products, row: row),
      ],
    );
  }
}

/// One row of the grid. Long lists use it alone, to build only what is seen.
class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.products, required this.row});

  final List<Product> products;
  final int row;

  static int countFor(List<Product> products) => (products.length / 2).ceil();

  @override
  Widget build(BuildContext context) {
    final second = row * 2 + 1;
    return _TwoColumns(
      left: ProductCard(product: products[row * 2]),
      right: second < products.length
          ? ProductCard(product: products[second])
          : const SizedBox.shrink(),
    );
  }
}

/// Gray shapes where the cards will be.
class LoadingProducts extends StatelessWidget {
  const LoadingProducts({super.key});

  @override
  Widget build(BuildContext context) {
    const shape = LoadingShape(height: 240, radius: 18);
    return const Column(
      children: [
        _TwoColumns(left: shape, right: shape),
        _TwoColumns(left: shape, right: shape),
      ],
    );
  }
}

class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}
