import 'package:flutter/painting.dart';

/// The background of a banner, chosen in the panel to suit its product. Same
/// colors as the panel (src/lib/banners.ts).
enum BannerColor {
  coffee(Color(0xFF3A2214), Color(0xFFA8743F), Color(0xFFF3E2CB)),
  green(Color(0xFF0F3D27), Color(0xFF5BA65C), Color(0xFFDDF0D6)),
  blue(Color(0xFF003E73), Color(0xFF4A9BD6), Color(0xFFD5E9F7)),
  turquoise(Color(0xFF04474F), Color(0xFF35A9AB), Color(0xFFD2F0EE)),
  pink(Color(0xFF7A0E48), Color(0xFFE261A3), Color(0xFFFCE0ED)),
  purple(Color(0xFF33205C), Color(0xFF8D6CC2), Color(0xFFE9E0F7));

  const BannerColor(this.dark, this.edge, this.light);

  /// One that this version of the app doesn't know is blue.
  factory BannerColor.fromJson(Object? json) =>
      values.firstWhere((color) => color.name == json, orElse: () => blue);

  /// Over the mountains, behind the text.
  final Color dark;

  /// Around the product, from the edges to the middle.
  final Color edge;
  final Color light;
}
