import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Calls [onReturn] when they see this screen again: they closed what was open
/// over it, or came back to the app. It isn't called when the screen opens.
class RefreshOnReturn extends StatefulWidget {
  const RefreshOnReturn({
    super.key,
    required this.onReturn,
    required this.child,
  });

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<RefreshOnReturn> createState() => _RefreshOnReturnState();
}

class _RefreshOnReturnState extends State<RefreshOnReturn> {
  late final AppLifecycleListener _lifecycle;
  late final GoRouter _router;
  late LocalKey _page;

  /// Whether nothing is open over this screen.
  bool? _isOnTop;
  bool _leftTheApp = false;

  @override
  void initState() {
    super.initState();
    _router = GoRouter.of(context);
    _router.routerDelegate.addListener(_pageChanged);
    _lifecycle = AppLifecycleListener(
      onHide: () => _leftTheApp = true,
      onResume: _appResumed,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = GoRouterState.of(context).pageKey;
    _isOnTop ??= _isLastPage();
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_pageChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  bool _isLastPage() =>
      _router.routerDelegate.currentConfiguration.lastOrNull?.pageKey == _page;

  void _pageChanged() {
    final wasOnTop = _isOnTop ?? true;
    final isOnTop = _isLastPage();
    _isOnTop = isOnTop;
    if (isOnTop && !wasOnTop) widget.onReturn();
  }

  /// A system message over the app also resumes it, without leaving it.
  void _appResumed() {
    if (!_leftTheApp) return;
    _leftTheApp = false;
    if (_isOnTop ?? true) widget.onReturn();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
