import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Asks before deleting the account, and stays open while it's deleted or if
/// it couldn't be. Returns true when it was deleted.
Future<bool> showDeleteAccountSheet(
  BuildContext context, {
  required Future<void> Function() onDelete,
}) async {
  final isDeleted = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // Dragging would close it while the account is being deleted
    enableDrag: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.sheetRadius),
      ),
    ),
    builder: (_) => _DeleteAccountSheet(onDelete: onDelete),
  );
  return isDeleted ?? false;
}

class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet({required this.onDelete});

  final Future<void> Function() onDelete;

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  bool _isDeleting = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _isDeleting = true;
      _error = null;
    });
    try {
      await widget.onDelete();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _error = error.message;
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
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
              Text('¿Eliminar tu cuenta?', style: AppTextStyles.title),
              const SizedBox(height: 10),
              Text(
                'Perderás tu cuenta, tus datos y tu historial de pedidos. '
                'No podrás deshacerlo.',
                style: AppTextStyles.bodyLarge,
              ),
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
                label: 'Eliminar mi cuenta',
                background: AppTheme.danger,
                foreground: Colors.white,
                isLoading: _isDeleting,
                onTap: _delete,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Cancelar',
                background: AppTheme.paleNavy,
                onTap: _isDeleting
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
