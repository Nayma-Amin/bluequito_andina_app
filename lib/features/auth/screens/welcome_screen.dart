import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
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
    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: Stack(
        children: [
          const Positioned.fill(
            child: MountainBackground(
              sky: AppTheme.aqua,
              sun: Sun(x: .74, y: 176, radius: 50),
              layers: [
                RidgeLayer(
                  top: 170,
                  amplitude: 150,
                  color: Color(0xFF6FD3DF),
                  facetColor: Color(0xFF8BDDE7),
                ),
                RidgeLayer(
                  top: 235,
                  amplitude: 150,
                  color: AppTheme.teal,
                  shape: RidgeShape.hills,
                  facetColor: Color(0xFF2CC0D2),
                ),
                RidgeLayer(
                  top: 300,
                  amplitude: 140,
                  color: AppTheme.deepTeal,
                  shape: RidgeShape.foothills,
                ),
                RidgeLayer(top: 370, amplitude: 110, color: AppTheme.navy),
              ],
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(26, 18, 26, 150),
                          child: Image.asset(
                            AssetConst.appLogo,
                            height: 86,
                            semanticLabel: 'Andina',
                          ),
                        ),
                      ),
                      _buildForm(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tu bienestar natural empieza aquí',
              style: AppTextStyles.display.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 18),
            AuthTabSwitch(
              isRegister: _isRegister,
              onChanged: (value) => setState(() => _isRegister = value),
            ),
            const SizedBox(height: 16),
            if (_isRegister) ...[
              AuthTextField(
                label: 'Nombre completo',
                hint: 'María Ejemplo',
                controller: _nameCtrl,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
              ),
              AuthTextField(
                label: 'Teléfono',
                hint: '099 000 0000',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
            ],
            AuthTextField(
              label: 'Correo electrónico',
              hint: 'maria@ejemplo.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            AuthTextField(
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
                    style: AppTextStyles.link,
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
