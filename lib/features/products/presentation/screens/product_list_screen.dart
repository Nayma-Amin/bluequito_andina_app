import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/search_field.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_filter_chips.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_grid.dart';

/// Screen 4. Product list with search and filters.
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key, this.initialCategory});

  final ProductCategory? initialCategory;

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchCtrl = TextEditingController();
  late ProductFilter _filter = ProductFilter(category: widget.initialCategory);

  void _clear() {
    _searchCtrl.clear();
    setState(() => _filter = const ProductFilter());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = _filter.apply(ref.watch(productsProvider));

    return Scaffold(
      body: Column(
        children: [
          NavyAppBar(title: _filter.category?.label ?? 'Productos'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: SearchField(
              hint: 'Buscar productos',
              controller: _searchCtrl,
              onChanged: (text) =>
                  setState(() => _filter = _filter.copyWith(query: text)),
            ),
          ),
          ProductFilterChips(
            filter: _filter,
            onChanged: (filter) => setState(() => _filter = filter),
          ),
          Expanded(
            child: products.isEmpty
                ? StatusMessage(
                    title: 'No encontramos productos',
                    message: 'Prueba con otra palabra o quita los filtros.',
                    actionLabel: 'Ver todos',
                    onAction: _clear,
                  )
                : ListView(
                    padding: EdgeInsets.only(
                      top: 12,
                      bottom: BottomNavBar.spaceBelow(context),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                        child: Text(
                          products.length == 1
                              ? '1 resultado'
                              : '${products.length} resultados',
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                      ProductGrid(products: products),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
