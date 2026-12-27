import 'dart:ui';

/// The hanging curve from the cover of andina's catalog.
///
/// It starts at [edge] on both sides of the screen and goes down to [lowest]
/// in the middle.
class CoverCurve {
  const CoverCurve({required this.edge, required this.lowest});

  final double edge;
  final double lowest;

  static const _steps = 48;

  /// Point of the curve at [t], from 0 (left side) to 1 (right side).
  Offset pointAt(double t, double width) =>
      Offset(t * width, edge + (lowest - edge) * 4 * t * (1 - t));

  /// Everything above the curve.
  Path above(double width) {
    return Path()
      ..lineTo(width, 0)
      ..lineTo(width, edge)
      ..quadraticBezierTo(width / 2, 2 * lowest - edge, 0, edge)
      ..close();
  }

  /// Gold strip that hangs from the curve, thicker in the middle.
  Path ribbon(double width, double thickness) => _strip(
    width,
    0,
    1,
    above: (_) => 1,
    below: (t) => thickness * (.4 + .6 * 4 * t * (1 - t)),
  );

  /// Line of even [thickness] on the curve, between [from] and [to].
  Path track(
    double width,
    double thickness, {
    double from = 0,
    double to = 1,
  }) => _strip(
    width,
    from,
    to,
    above: (_) => thickness / 2,
    below: (_) => thickness / 2,
  );

  Path _strip(
    double width,
    double from,
    double to, {
    required double Function(double t) above,
    required double Function(double t) below,
  }) {
    final top = <Offset>[];
    final bottom = <Offset>[];
    for (var i = 0; i <= _steps; i++) {
      final t = from + (to - from) * i / _steps;
      final point = pointAt(t, width);
      top.add(point.translate(0, -above(t)));
      bottom.add(point.translate(0, below(t)));
    }
    return Path()..addPolygon([...top, ...bottom.reversed], true);
  }

  @override
  bool operator ==(Object other) =>
      other is CoverCurve && other.edge == edge && other.lowest == lowest;

  @override
  int get hashCode => Object.hash(edge, lowest);
}
