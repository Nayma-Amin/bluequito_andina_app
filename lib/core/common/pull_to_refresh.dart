import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';

/// Pulling [child] down loads the newest. When it fails, what was on the
/// screen stays, and a short message says why.
///
/// [child] needs [physics] to be pulled when everything fits on the screen.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    super.key,
    required this.onRefresh,
    this.edgeOffset = 0,
    required this.child,
  });

  /// For something that fills the screen and isn't a list, such as a message.
  PullToRefresh.filled({
    super.key,
    required this.onRefresh,
    required Widget child,
  }) : edgeOffset = 0,
       child = CustomScrollView(
         physics: physics,
         slivers: [SliverFillRemaining(child: child)],
       );

  static const ScrollPhysics physics = AlwaysScrollableScrollPhysics(
    parent: ClampingScrollPhysics(),
  );

  final Future<void> Function() onRefresh;

  /// Where the circle starts, so it isn't behind the status bar.
  final double edgeOffset;
  final Widget child;

  Future<void> _refresh() async {
    try {
      await onRefresh();
    } on ApiException catch (error) {
      ToastManager.show(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.navy,
      backgroundColor: Colors.white,
      edgeOffset: edgeOffset,
      onRefresh: _refresh,
      child: child,
    );
  }
}
