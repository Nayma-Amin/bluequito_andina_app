import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// "Ingresar" / "Crear cuenta" switch.
class AuthTabSwitch extends StatelessWidget {
  const AuthTabSwitch({
    super.key,
    required this.isRegister,
    required this.onChanged,
  });

  final bool isRegister;
  final ValueChanged<bool> onChanged;

  Widget _tab(String label, bool selected, bool value) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppTheme.navy : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: selected ? Colors.white : AppTheme.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.aqua,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _tab('Ingresar', !isRegister, false),
          _tab('Crear cuenta', isRegister, true),
        ],
      ),
    );
  }
}
