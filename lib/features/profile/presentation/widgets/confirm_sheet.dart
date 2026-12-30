import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Asks before doing something. Returns true when they confirmed.
///
/// With [onConfirm] it stays open while that is done, or if it couldn't be.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool isDanger = false,
  Future<void> Function()? onConfirm,
}) async {
  final isDone = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // Dragging would close it while [onConfirm] is being done
    enableDrag: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.sheetRadius),
      ),
    ),
    builder: (_) => _ConfirmSheet(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      isDanger: isDanger,
      onConfirm: onConfirm,
    ),
  );
  return isDone ?? false;
}

class _ConfirmSheet extends StatefulWidget {
  const _ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.isDanger,
    required this.onConfirm,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool isDanger;
  final Future<void> Function()? onConfirm;

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> {
  bool _isBusy = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await widget.onConfirm?.call();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error.message;
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isBusy,
      child: SafeArea(
        // The camera of some phones is on one side, away from the sheet
        left: false,
        right: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: AppTextStyles.title),
              const SizedBox(height: 10),
              Text(widget.message, style: AppTextStyles.bodyLarge),
              if (_error case final error?) ...[
                const SizedBox(height: 14),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppTheme.danger,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              PrimaryButton(
                label: widget.confirmLabel,
                background: widget.isDanger ? AppTheme.danger : AppTheme.gold,
                foreground: widget.isDanger ? Colors.white : AppTheme.navy,
                isLoading: _isBusy,
                onTap: _confirm,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Cancelar',
                background: AppTheme.paleNavy,
                onTap: _isBusy ? null : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
