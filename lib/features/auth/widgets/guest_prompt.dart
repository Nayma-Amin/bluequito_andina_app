import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Asks a visitor to log in or register, and then continues to [next].
class GuestPrompt extends StatelessWidget {
  const GuestPrompt({
    super.key,
    required this.title,
    required this.message,
    required this.next,
    this.beforeOpen,
  });

  final String title;
  final String message;
  final String next;

  /// Runs before opening the login, to close the sheet that shows this.
  final VoidCallback? beforeOpen;

  void _open(BuildContext context, {bool register = false}) {
    final router = GoRouter.of(context);
    beforeOpen?.call();
    router.push(Routes.loginThen(next, register: register));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.title,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium,
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Ingresar', onTap: () => _open(context)),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Crear cuenta',
          background: AppTheme.paleNavy,
          onTap: () => _open(context, register: true),
        ),
      ],
    );
  }
}

/// The same question over the current screen, e.g. before paying.
void showGuestSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String next,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.sheetRadius),
      ),
    ),
    builder: (sheetContext) => SafeArea(
      // The camera of some phones is on one side, away from the sheet
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: GuestPrompt(
          title: title,
          message: message,
          next: next,
          beforeOpen: () => Navigator.of(sheetContext).pop(),
        ),
      ),
    ),
  );
}
