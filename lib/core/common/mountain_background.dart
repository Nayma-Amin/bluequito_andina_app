import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Outline of one mountain range. Points are fractions: x of the width,
/// y of the layer's [RidgeLayer.amplitude].
enum RidgeShape {
  peaks([
    Offset(0, .62), Offset(.10, .40), Offset(.17, .50), Offset(.31, .10), //
    Offset(.40, .34), Offset(.47, .24), Offset(.60, .60), Offset(.72, .36),
    Offset(.80, .48), Offset(.92, .18), Offset(1, .38),
  ]),
  hills([
    Offset(0, .30), Offset(.12, .55), Offset(.24, .32), Offset(.36, .62), //
    Offset(.52, .20), Offset(.63, .46), Offset(.70, .38), Offset(.84, .66),
    Offset(1, .28),
  ]),
  foothills([
    Offset(0, .60), Offset(.15, .34), Offset(.27, .56), Offset(.44, .40), //
    Offset(.58, .64), Offset(.76, .30), Offset(.88, .52), Offset(1, .42),
  ]);

  const RidgeShape(this.points);

  final List<Offset> points;
}

class RidgeLayer {
  const RidgeLayer({
    required this.top,
    required this.amplitude,
    required this.color,
    this.shape = RidgeShape.peaks,
    this.facetColor,
  });

  /// Distance from the top of the painted area to the layer.
  final double top;
  final double amplitude;
  final Color color;
  final RidgeShape shape;

  /// Lighter side of each peak. No facets when null.
  final Color? facetColor;

  Path outline(Size size) {
    final path = Path()..moveTo(0, size.height);
    for (final p in shape.points) {
      path.lineTo(p.dx * size.width, top + p.dy * amplitude);
    }
    return path
      ..lineTo(size.width, size.height)
      ..close();
  }
}

class Sun {
  const Sun({required this.x, required this.y, required this.radius});

  /// Fraction of the width.
  final double x;
  final double y;
  final double radius;
}

/// Layered Andes behind headers, banners and cards.
class MountainBackground extends StatelessWidget {
  const MountainBackground({
    super.key,
    required this.layers,
    this.sky,
    this.sun,
    this.child,
  });

  final List<RidgeLayer> layers;
  final Color? sky;
  final Sun? sun;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MountainPainter(layers: layers, sky: sky, sun: sun),
      child: child ?? const SizedBox.expand(),
    );
  }
}

class _MountainPainter extends CustomPainter {
  const _MountainPainter({required this.layers, this.sky, this.sun});

  final List<RidgeLayer> layers;
  final Color? sky;
  final Sun? sun;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..isAntiAlias = true;

    if (sky != null) {
      canvas.drawRect(Offset.zero & size, paint..color = sky!);
    }
    if (sun != null) {
      canvas.drawCircle(
        Offset(sun!.x * size.width, sun!.y),
        sun!.radius,
        paint..color = AppTheme.yellow,
      );
    }
    for (final layer in layers) {
      canvas.drawPath(layer.outline(size), paint..color = layer.color);
      if (layer.facetColor != null) {
        _paintFacets(canvas, size, layer, paint..color = layer.facetColor!);
      }
    }
  }

  void _paintFacets(Canvas canvas, Size size, RidgeLayer layer, Paint paint) {
    final points = [
      for (final p in layer.shape.points)
        Offset(p.dx * size.width, layer.top + p.dy * layer.amplitude),
    ];
    for (var i = 1; i < points.length - 1; i++) {
      final peak = points[i];
      final next = points[i + 1];
      if (peak.dy >= points[i - 1].dy || peak.dy >= next.dy) continue;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(next.dx, next.dy)
          ..lineTo(peak.dx + (next.dx - peak.dx) * .35, size.height)
          ..lineTo(peak.dx - 6, size.height)
          ..lineTo(peak.dx + 7, peak.dy + layer.amplitude * .35)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MountainPainter old) =>
      old.layers != layers || old.sky != sky || old.sun != sun;
}
