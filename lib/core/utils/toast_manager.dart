import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Short messages at the bottom of the screen.
class ToastManager {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void show(String message) {
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
          ),
          backgroundColor: AppTheme.navy,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      );
  }

  // TODO(whatsapp): open the chat once Andina confirms the business number.
  static void whatsAppPending() =>
      show('WhatsApp se conectará con el número de Andina');
}
