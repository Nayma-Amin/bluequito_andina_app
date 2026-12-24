class NavBarItem {
  const NavBarItem({
    required this.label,
    required this.route,
    required this.iconPath,
    this.isFullScreen = false,
  });

  final String label;
  final String route;
  final String iconPath;

  /// Opens on top of the tabs instead of switching tab (the cart).
  final bool isFullScreen;
}
