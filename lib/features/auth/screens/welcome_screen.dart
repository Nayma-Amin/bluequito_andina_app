import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/validations.dart';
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

  /// What is wrong with each field, by its name in the API.
  Map<String, String> _errors = {};

  /// An error that isn't about one field.
  String? _formError;
  bool _emailTaken = false;
  bool _isSending = false;

  Map<String, String> _check() {
    final password = _passwordCtrl.text;
    final found = {
      if (_isRegister) ...{
        'name': Validation.validateName(_nameCtrl.text),
        'phone': Validation.validatePhone(_phoneCtrl.text),
      },
      'email': Validation.validateEmail(_emailCtrl.text),
      'password': _isRegister
          ? Validation.validatePassword(password)
          : Validation.validateRequired(password, 'tu contraseña'),
    };
    return {
      for (final MapEntry(:key, :value) in found.entries) key: ?value,
    };
  }

  Future<void> _submit() async {
    if (_isSending) return;
    FocusScope.of(context).unfocus();
    final errors = _check();
    setState(() {
      _errors = errors;
      _formError = null;
      _emailTaken = false;
      _isSending = errors.isEmpty;
    });
    if (errors.isNotEmpty) return;

    final auth = ref.read(authProvider.notifier);
    final email = _emailCtrl.text.trim();
    try {
      if (_isRegister) {
        await auth.register(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          email: email,
          password: _passwordCtrl.text,
        );
      } else {
        await auth.login(email: email, password: _passwordCtrl.text);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _showError(error));
      return;
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
    if (!mounted) return;
    TextInput.finishAutofillContext();
    _continue();
  }

  void _showError(ApiException error) {
    const fields = {'name', 'phone', 'email', 'password'};
    if (error.field case final field? when fields.contains(field)) {
      _errors = {field: error.message};
    } else {
      _formError = error.message;
    }
    _emailTaken = error.code == 'EMAIL_TAKEN';
  }

  void _clearError(String field) {
    if (!_errors.containsKey(field)) return;
    setState(() {
      _errors = {..._errors}..remove(field);
      if (field == 'email') _emailTaken = false;
    });
  }

  void _showTab({required bool register}) {
    setState(() {
      _isRegister = register;
      _errors = {};
      _formError = null;
      _emailTaken = false;
    });
  }

  void _continue() {
    if (widget.next == Routes.checkout) {
      // Keeps the cart behind, so the back button returns to it.
      context.pushReplacement(Routes.checkout);
    } else {
      context.go(widget.next ?? Routes.home);
    }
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
            AbsorbPointer(absorbing: _isSending, child: _buildForm()),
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
              onChanged: (value) => _showTab(register: value),
            ),
            const SizedBox(height: 16),
            if (_isRegister) ...[
              AuthTextField(
                key: const ValueKey('name'),
                onNavy: true,
                label: 'Nombre completo',
                errorText: _errors['name'],
                onChanged: (_) => _clearError('name'),
                hint: 'María Ejemplo',
                controller: _nameCtrl,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
              ),
              AuthTextField(
                key: const ValueKey('phone'),
                onNavy: true,
                label: 'Teléfono',
                errorText: _errors['phone'],
                onChanged: (_) => _clearError('phone'),
                hint: '099 000 0000',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
              ),
            ],
            AuthTextField(
              key: const ValueKey('email'),
              onNavy: true,
              label: 'Correo electrónico',
              errorText: _errors['email'],
              onChanged: (_) => _clearError('email'),
              hint: 'maria@ejemplo.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            if (_emailTaken)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _showTab(register: false),
                  child: Text(
                    'Ingresar con este correo',
                    style: AppTextStyles.link.copyWith(color: AppTheme.gold),
                  ),
                ),
              ),
            AuthTextField(
              key: const ValueKey('password'),
              onNavy: true,
              label: 'Contraseña',
              errorText: _errors['password'],
              onChanged: (_) => _clearError('password'),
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
            if (_formError case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppTheme.dangerSoft,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            PrimaryButton(
              isLoading: _isSending,
              label: _isRegister ? 'Crear cuenta' : 'Ingresar',
              onTap: _submit,
            ),
            if (widget.next == null) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => context.go(Routes.home),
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
