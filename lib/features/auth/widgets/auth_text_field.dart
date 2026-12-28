import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Labelled input used on login, registration and the profile sheets.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.onNavy = false,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;

  /// White label and field, for the navy login screen.
  final bool onNavy;

  /// What is wrong with this field, shown under it.
  final String? errorText;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _hidden = widget.isPassword;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: 1.6),
  );

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: AppTextStyles.labelSmall.copyWith(
              color: widget.onNavy ? Colors.white : null,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: widget.controller,
            obscureText: _hidden,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            textCapitalization: widget.textCapitalization,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            inputFormatters: widget.inputFormatters,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              filled: true,
              fillColor: widget.onNavy ? Colors.white : AppTheme.inputFill,
              hintText: widget.hint,
              hintStyle: AppTextStyles.bodyLarge.copyWith(
                color: AppTheme.textSecondary,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: _border(
                hasError ? AppTheme.danger : Colors.transparent,
              ),
              focusedBorder: _border(
                widget.onNavy ? AppTheme.gold : AppTheme.navy,
              ),
              suffixIcon: widget.isPassword
                  ? RoundIconButton(
                      icon: AssetConst.eye,
                      label: _hidden
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      background: Colors.transparent,
                      color: _hidden ? AppTheme.textSecondary : AppTheme.navy,
                      iconSize: 20,
                      onTap: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
            ),
          ),
          if (widget.errorText case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: widget.onNavy
                        ? AppTheme.dangerSoft
                        : AppTheme.danger,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
