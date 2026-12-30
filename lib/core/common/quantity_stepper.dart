import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 40.0 : 46.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RoundIconButton(
          icon: AssetConst.minus,
          label: 'Quitar uno',
          size: size,
          iconSize: 18,
          color: quantity > min ? AppTheme.navy : AppTheme.switchOff,
          onTap: quantity > min ? () => onChanged(quantity - 1) : null,
        ),
        SizedBox(
          width: compact ? 34 : 42,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('$quantity', style: AppTextStyles.labelLarge),
          ),
        ),
        RoundIconButton(
          icon: AssetConst.plus,
          label: 'Agregar uno',
          size: size,
          iconSize: 18,
          color: quantity < max ? AppTheme.navy : AppTheme.switchOff,
          onTap: quantity < max ? () => onChanged(quantity + 1) : null,
        ),
      ],
    );
  }
}
