import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_card.dart';

/// Two columns of equal cards.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  Widget _column(int side) {
    return Column(
      children: [
        for (var i = side; i < products.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProductCard(product: products[i]),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _column(0)),
          const SizedBox(width: 12),
          Expanded(child: _column(1)),
        ],
      ),
    );
  }
}
