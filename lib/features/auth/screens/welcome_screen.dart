import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_tab_switch.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Screen 1. Welcome, login and registration.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.next, this.startOnRegister = false});

  /// Where to continue after entering. Home when null.
  final String? next;
  final bool startOnRegister;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  late bool _isRegister = widget.startOnRegister;

  // TODO(auth): check the fields and the account once the backend is ready.
  void _submit() {
    FocusScope.of(context).unfocus();
    ref.read(isGuestProvider.notifier).state = false;
    if (widget.next == Routes.checkout) {
      // Keeps the cart behind, so the back button returns to it.
      context.pushReplacement(Routes.checkout);
    } else {
      context.go(widget.next ?? Routes.home);
    }
  }

  void _enterAsGuest() {
    ref.read(isGuestProvider.notifier).state = true;
    context.go(Routes.home);
  }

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
                if (widget.next != null)
                  Positioned(
                    left: 18,
                    top: MediaQuery.paddingOf(context).top + 6,
                    child: RoundIconButton(
                      icon: AssetConst.back,
                      label: 'Volver',
                      background: Colors.white,
                      onTap: () => goBack(context),
                    ),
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
                  onPressed: () => context.push(Routes.recover),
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
            if (widget.next == null) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: _enterAsGuest,
                child: Text(
                  'Continuar sin cuenta',
                  style: AppTextStyles.label.copyWith(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
