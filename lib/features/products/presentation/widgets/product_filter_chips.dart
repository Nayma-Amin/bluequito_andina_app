import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';

class ProductFilterChips extends StatelessWidget {
  const ProductFilterChips({
    super.key,
    required this.filter,
    required this.categories,
    required this.onChanged,
  });

  final ProductFilter filter;
  final List<ProductCategory> categories;
  final ValueChanged<ProductFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: [
          _FilterChip(
            label: 'Hasta \$30',
            selected: filter.upTo30,
            onTap: () => onChanged(filter.copyWith(upTo30: !filter.upTo30)),
          ),
          _FilterChip(
            label: 'Disponible',
            selected: filter.availableOnly,
            onTap: () => onChanged(
              filter.copyWith(availableOnly: !filter.availableOnly),
            ),
          ),
          _FilterChip(
            label: 'Ofertas',
            selected: filter.offersOnly,
            onTap: () =>
                onChanged(filter.copyWith(offersOnly: !filter.offersOnly)),
          ),
          for (final category in categories)
            _FilterChip(
              label: category.name,
              selected: filter.categoryId == category.id,
              onTap: () => onChanged(
                filter.withCategory(
                  filter.categoryId == category.id ? null : category.id,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppTheme.navy : AppTheme.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(
              color: selected ? AppTheme.navy : AppTheme.outline,
              width: 1.4,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: selected ? Colors.white : AppTheme.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
