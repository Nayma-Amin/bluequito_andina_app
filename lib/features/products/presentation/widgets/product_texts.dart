import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

enum _Section {
  description('Descripción'),
  benefits('Beneficios'),
  usage('Modo de uso');

  const _Section(this.label);

  final String label;

  bool isIn(Product product) => switch (this) {
    description => product.description.isNotEmpty,
    benefits => product.benefits.isNotEmpty,
    usage => product.usage.isNotEmpty,
  };
}

/// Description, benefits and how to use it, one at a time. The ones without a
/// text in the panel aren't shown.
class ProductTexts extends StatefulWidget {
  const ProductTexts({super.key, required this.product});

  final Product product;

  @override
  State<ProductTexts> createState() => _ProductTextsState();
}

class _ProductTextsState extends State<ProductTexts> {
  _Section _chosen = _Section.description;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final sections = [
      for (final section in _Section.values)
        if (section.isIn(product)) section,
    ];
    if (sections.isEmpty) return const SizedBox.shrink();
    final open = sections.contains(_chosen) ? _chosen : sections.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.paleNavy,
            borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          ),
          child: Row(
            children: [
              for (final section in sections)
                Expanded(
                  child: _Tab(
                    label: section.label,
                    isOpen: section == open,
                    onTap: () => setState(() => _chosen = section),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        switch (open) {
          _Section.description => _text(product.description),
          _Section.benefits => _Benefits(product.benefits),
          _Section.usage => _text(product.usage),
        },
      ],
    );
  }

  Widget _text(String text) =>
      Text(text, style: AppTextStyles.bodyMedium.copyWith(height: 1.5));
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.isOpen, required this.onTap});

  final String label;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 42,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: isOpen ? AppTheme.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isOpen ? Colors.white : AppTheme.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits(this.benefits);

  final List<String> benefits;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final benefit in benefits)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppTheme.gold,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(
                    AssetConst.check,
                    size: 13,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    benefit,
                    style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
