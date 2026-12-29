import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/catalog_title.dart';
import 'package:bluequito_andina_app/core/common/logo_ribbon.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';

/// Shown while the app checks if somebody is logged in.
///
/// The launch screen of iOS has the same photo in the same place, so only the
/// logo seems to arrive.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _shortestTime = Duration(milliseconds: 2400);
  static const _photo = AssetImage(AssetConst.cover);

  bool _started = false;
  bool _photoReady = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  /// Keeps the phone's launch screen until the photo is ready, so there is no
  /// white flash in between.
  Future<void> _start() async {
    final binding = WidgetsBinding.instance..deferFirstFrame();
    await Future.wait([
      precacheImage(_photo, context),
      // For Welcome, where the gold curve comes in moving
      precacheImage(const AssetImage(AssetConst.goldFoil), context),
    ]);
    binding.allowFirstFrame();
    if (!mounted) return;
    setState(() => _photoReady = true);
    await _open();
  }

  Future<void> _open() async {
    final shown = Future<void>.delayed(_shortestTime);
    try {
      await ref.read(authProvider.notifier).restore();
    } on ApiException {
      if (mounted) setState(() => _failed = true);
      return;
    }
    await shown;
    if (!mounted) return;
    if (ref.read(isGuestProvider)) {
      context.go(Routes.welcome, extra: Routes.splash);
    } else {
      context.go(Routes.home);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _open();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: _photo,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
          if (_photoReady) ...[
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1300),
                // Waits for the ribbon to come down.
                curve: const Interval(.45, 1, curve: Curves.easeOut),
                builder: (_, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: const CatalogTitle(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: -1, end: 0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (_, y, child) => FractionalTranslation(
                  translation: Offset(0, y),
                  child: child,
                ),
                child: const Center(child: LogoRibbon(width: LogoRibbon.splashWidth)),
              ),
            ),
          ],
          if (_failed)
            Positioned(
              left: 18,
              right: 18,
              bottom: math.max(18, MediaQuery.paddingOf(context).bottom),
              child: _NoConnection(onRetry: _retry),
            ),
        ],
      ),
    );
  }
}

class _NoConnection extends StatelessWidget {
  const _NoConnection({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.sheetRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'No pudimos conectar',
            textAlign: TextAlign.center,
            style: AppTextStyles.section,
          ),
          const SizedBox(height: 6),
          Text(
            'Revisa tu internet e inténtalo otra vez.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Intentar otra vez',
            height: 50,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}
