import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';

/// Shows what a provider loaded, [loading] while it loads, or the error.
///
/// What was loaded before stays on the screen while it is loaded again.
class AsyncContent<T> extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.state,
    required this.onRetry,
    required this.loading,
    required this.builder,
  });

  final AsyncValue<T> state;
  final VoidCallback onRetry;
  final Widget loading;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    if (state.hasValue) return builder(state.requireValue);
    if (state.isLoading) return loading;
    return StatusMessage.error(state.error!, onRetry: onRetry);
  }
}

/// Loads [provider] again when a screen opens, so it shows the changes made
/// in the panel. The first time, the screen already loads it.
void refreshOnOpen<T>(WidgetRef ref, FutureProvider<T> provider) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (ref.context.mounted) refreshOnReturn(ref, provider);
  });
}

/// Loads [provider] again, unless it is already loading. What was loaded stays
/// on the screen meanwhile, and also when it fails.
void refreshOnReturn<T>(WidgetRef ref, FutureProvider<T> provider) {
  if (!ref.read(provider).isLoading) ref.invalidate(provider);
}
