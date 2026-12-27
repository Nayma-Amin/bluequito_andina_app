import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_tab_switch.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Screen 1. Welcome, login and registration.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegister = false;

  // TODO(auth): check the fields and the account once the backend is ready.
  void _submit() {
    FocusScope.of(context).unfocus();
    context.go(Routes.home);
  }

  void _forgotPassword() =>
      ToastManager.show('Te enviaremos un correo para recuperarla');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photoHeight = math.max(
      MediaQuery.paddingOf(context).top + 190,
      MediaQuery.sizeOf(context).height * .35,
    );

    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                CoverPhoto(
                  curve: CoverCurve(
                    edge: photoHeight - 86,
                    lowest: photoHeight,
                  ),
                  thickness: 20,
                  alignment: const Alignment(0, -.9),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Center(child: LogoRibbon(width: 104)),
                ),
              ],
            ),
            _buildForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        math.max(24, MediaQuery.paddingOf(context).bottom + 10),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Líder en productos naturales',
                style: AppTextStyles.title.copyWith(color: AppTheme.gold),
              ),
            ),
            const SizedBox(height: 18),
            AuthTabSwitch(
              isRegister: _isRegister,
              onChanged: (value) => setState(() => _isRegister = value),
            ),
            const SizedBox(height: 16),
            if (_isRegister) ...[
              AuthTextField(
                onNavy: true,
                label: 'Nombre completo',
                hint: 'María Ejemplo',
                controller: _nameCtrl,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
              ),
              AuthTextField(
                onNavy: true,
                label: 'Teléfono',
                hint: '099 000 0000',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
            ],
            AuthTextField(
              onNavy: true,
              label: 'Correo electrónico',
              hint: 'maria@ejemplo.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            AuthTextField(
              onNavy: true,
              label: 'Contraseña',
              hint: 'Al menos 8 caracteres',
              controller: _passwordCtrl,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: [
                _isRegister
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              onSubmitted: (_) => _submit(),
            ),
            if (!_isRegister)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _forgotPassword,
                  child: Text(
                    '¿Olvidaste tu contraseña?',
                    style: AppTextStyles.link.copyWith(color: AppTheme.gold),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            PrimaryButton(
              label: _isRegister ? 'Crear cuenta' : 'Ingresar',
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
