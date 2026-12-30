import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/catalog_title.dart';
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
  const WelcomeScreen({
    super.key,
    this.next,
    this.startOnRegister = false,
    this.fromSplash = false,
  });

  /// Until this ends, the screen before is still seen behind.
  static const fadeTime = Duration(milliseconds: 200);

  /// Where to continue after entering. Home when null.
  final String? next;
  final bool startOnRegister;

  /// The photo starts as big as on the splash screen, and the rest slides up.
  final bool fromSplash;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  /// From the splash screen, at 0, to this one, at 1.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: widget.fromSplash ? 0 : 1,
  );
  late final _photoIntro = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, .65, curve: Curves.easeInOutCubic),
  );

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late bool _isRegister = widget.startOnRegister;

  /// What is wrong with each field, by its name in the API.
  Map<String, String> _errors = {};

  /// An error that isn't about one field.
  String? _formError;
  bool _emailTaken = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    if (widget.fromSplash) _startIntro();
  }

  Future<void> _startIntro() async {
    await Future<void>.delayed(WelcomeScreen.fadeTime);
    if (!mounted) return;
    // Some people turn off the animations of their phone
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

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
    if (errors.isNotEmpty) {
      _showFirstField();
      return;
    }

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

  /// The messages are under the fields, which can be scrolled out of view.
  void _showFirstField() {
    _scrollCtrl.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _showError(ApiException error) {
    const fields = {'name', 'phone', 'email', 'password'};
    if (error.field case final field? when fields.contains(field)) {
      _errors = {field: error.message};
      _showFirstField();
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
    _photoIntro.dispose();
    _intro.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  /// Below this height there is no room to keep the photo still.
  static const _shortScreen = 600.0;

  @override
  Widget build(BuildContext context) {
    final isShort = MediaQuery.sizeOf(context).height < _shortScreen;
    final header = _buildHeader(shrinks: !isShort);
    final form = AbsorbPointer(absorbing: _isSending, child: _buildForm());

    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: isShort
          ? SingleChildScrollView(
              controller: _scrollCtrl,
              physics: const ClampingScrollPhysics(),
              child: Column(children: [header, form]),
            )
          : Column(
              children: [
                header,
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollCtrl,
                    physics: const ClampingScrollPhysics(),
                    child: form,
                  ),
                ),
              ],
            ),
    );
  }

  double _photoHeightOf(BuildContext context) => math.max(
    MediaQuery.paddingOf(context).top + 190,
    MediaQuery.sizeOf(context).height * .35,
  );

  /// Slides [child] up after the photo. The ones with a higher [order] come
  /// later.
  Widget _arrive(int order, Widget child) {
    final start = .3 + order * .06;
    return _Arriving(
      key: child.key,
      intro: _intro,
      photoIntro: _photoIntro,
      // Follows the edge of the photo, which starts at the bottom
      distance: MediaQuery.sizeOf(context).height - _photoHeightOf(context),
      interval: Interval(
        start,
        math.min(1, start + .4),
        curve: Curves.easeOutCubic,
      ),
      child: child,
    );
  }

  /// Photo, logo, slogan and tabs. They stay still while the form scrolls, so
  /// the logo never goes under the camera.
  Widget _buildHeader({required bool shrinks}) {
    final topInset = MediaQuery.paddingOf(context).top;
    // From 0, without the keyboard, to 1 when it is open. The photo gets
    // smaller then, to leave room for the fields.
    final keyboard = shrinks
        ? (MediaQuery.viewInsetsOf(context).bottom / 250).clamp(0.0, 1.0)
        : 0.0;
    final photoHeight = lerpDouble(
      _photoHeightOf(context),
      topInset + 116,
      keyboard,
    )!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              height: photoHeight + _goldThickness,
              child: AnimatedBuilder(
                animation: _photoIntro,
                builder: (context, _) => _buildCover(
                  height: photoHeight,
                  depth: lerpDouble(86, 48, keyboard)!,
                ),
              ),
            ),
            if (widget.next != null)
              Positioned(
                left: 18,
                top: topInset + 6,
                child: RoundIconButton(
                  icon: AssetConst.back,
                  label: 'Volver',
                  background: Colors.white,
                  onTap: () => goBack(context),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _arrive(
          0,
          ClipRect(
            child: Align(
              heightFactor: 1 - keyboard,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        'Líder en productos naturales',
                        style: AppTextStyles.title.copyWith(
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const _Since(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _arrive(
          1,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AbsorbPointer(
              absorbing: _isSending,
              child: AuthTabSwitch(
                isRegister: _isRegister,
                onChanged: (value) => _showTab(register: value),
              ),
            ),
          ),
        ),
        // Fields disappear here, before they touch the tabs.
        const SizedBox(height: 12),
      ],
    );
  }

  static const _goldThickness = 20.0;

  /// The photo with the logo. When it comes from the splash screen, it starts
  /// covering everything and shrinks to [height].
  Widget _buildCover({required double height, required double depth}) {
    final t = _photoIntro.value;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final lowest = lerpDouble(screenHeight, height, t)!;
    return OverflowBox(
      alignment: Alignment.topCenter,
      minHeight: 0,
      maxHeight: double.infinity,
      child: Stack(
        children: [
          CoverPhoto(
            curve: CoverCurve(edge: lowest - depth * t, lowest: lowest),
            thickness: _goldThickness,
            alignment: Alignment(0, -.9 * t),
          ),
          if (t < 1)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: screenHeight,
              child: Opacity(
                opacity: 1 - const Interval(0, .4).transform(t),
                child: const Center(child: CatalogTitle()),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: LogoRibbon(
                width: lerpDouble(LogoRibbon.splashWidth, 104, t)!,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        math.max(24, MediaQuery.paddingOf(context).bottom + 10),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _arrive(
              2,
              _Growing(
                child: _isRegister
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                      )
                    : null,
              ),
            ),
            _arrive(
              3,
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
            _arrive(
              4,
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
            ),
            _arrive(
              5,
              _Growing(
                child: _isRegister
                    ? null
                    : Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.push(Routes.recover),
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: AppTextStyles.link.copyWith(
                              color: AppTheme.gold,
                            ),
                          ),
                        ),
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
            _arrive(
              6,
              PrimaryButton(
                isLoading: _isSending,
                label: _isRegister ? 'Crear cuenta' : 'Ingresar',
                onTap: _submit,
              ),
            ),
            if (widget.next == null) ...[
              const SizedBox(height: 4),
              _arrive(
                7,
                TextButton(
                  onPressed: () => context.go(Routes.home),
                  child: Text(
                    'Continuar sin cuenta',
                    style: AppTextStyles.label.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Desde 1994" between two gold lines, as on the splash screen.
class _Since extends StatelessWidget {
  const _Since();

  @override
  Widget build(BuildContext context) {
    const line = SizedBox(
      width: 56,
      height: 1.4,
      child: ColoredBox(color: AppTheme.gold),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        line,
        const SizedBox(width: 10),
        Text(
          'Desde 1994',
          style: AppTextStyles.label.copyWith(color: Colors.white),
        ),
        const SizedBox(width: 10),
        line,
      ],
    );
  }
}

/// Moves with the edge of the photo, and then a bit more on its own.
class _Arriving extends StatelessWidget {
  const _Arriving({
    super.key,
    required this.intro,
    required this.photoIntro,
    required this.distance,
    required this.interval,
    required this.child,
  });

  final Animation<double> intro;
  final Animation<double> photoIntro;
  final double distance;
  final Interval interval;
  final Widget child;

  static const _extraDistance = 70.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: intro,
      // The same widgets stay after it ends, so what was written isn't lost
      builder: (_, child) {
        final t = interval.transform(intro.value);
        return Transform.translate(
          offset: Offset(
            0,
            distance * (1 - photoIntro.value) + _extraDistance * (1 - t),
          ),
          child: Opacity(opacity: t, child: child),
        );
      },
      child: child,
    );
  }
}

/// Opens or closes its space smoothly when the tab changes.
class _Growing extends StatelessWidget {
  const _Growing({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: child ?? const SizedBox(width: double.infinity),
    );
  }
}
