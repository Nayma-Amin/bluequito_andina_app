import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// Order progress as a trail up the mountain, one stop per status.
class OrderTrail extends StatelessWidget {
  const OrderTrail({super.key, required this.status});

  final OrderStatus status;

  static const double height = 320;

  /// Stops from bottom to top. x is a fraction of the width.
  static const _stops = [
    Offset(.11, 284),
    Offset(.31, 210),
    Offset(.60, 124),
    Offset(.84, 40),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Estado del pedido: ${status.label}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final stops = [
              for (final s in _stops) Offset(s.dx * width, s.dy),
            ];
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrailPainter(stops: stops, reached: status.index),
                  ),
                ),
                for (final step in OrderStatus.values) ...[
                  _marker(step, stops[step.index]),
                  _label(step, stops[step.index], width),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _marker(OrderStatus step, Offset at) {
    final isCurrent = step == status;
    final isDone = step.index < status.index;
    final size = isCurrent ? 64.0 : 28.0;
    return Positioned(
      left: at.dx - size / 2,
      top: at.dy - size / 2,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCurrent
              ? AppTheme.yellow
              : isDone
              ? AppTheme.navy
              : Colors.white,
          border: Border.all(
            color: isCurrent ? Colors.white : AppTheme.navy,
            width: isCurrent ? 6 : 4,
          ),
        ),
        child: isCurrent
            ? const AppIcon(AssetConst.box, size: 27)
            : isDone
            ? const AppIcon(AssetConst.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _label(OrderStatus step, Offset at, double width) {
    final style = AppTextStyles.labelSmall.copyWith(
      fontWeight: step == status ? FontWeight.w700 : FontWeight.w600,
    );
    // The last stop is close to the edge, so its label goes on the left.
    if (step == OrderStatus.delivered) {
      return Positioned(
        right: width - at.dx + (step == status ? 40 : 22),
        top: at.dy - 10,
        child: Text(step.label, style: style),
      );
    }
    return Positioned(
      left: at.dx + (step == status ? 40 : 22),
      top: at.dy - 6,
      child: Text(step.label, style: style),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({required this.stops, required this.reached});

  final List<Offset> stops;

  /// Index of the current stop.
  final int reached;

  Path _segment(int i) {
    final a = stops[i];
    final b = stops[i + 1];
    final midY = (a.dy + b.dy) / 2;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(a.dx + 34, midY + 6, b.dx - 44, midY + 10, b.dx, b.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < stops.length - 1; i++) {
      canvas.drawPath(
        _segment(i),
        paint
          ..color = Colors.white
          ..strokeWidth = 13,
      );
    }
    for (var i = 0; i < stops.length - 1; i++) {
      final path = _segment(i);
      if (i < reached) {
        canvas.drawPath(
          path,
          paint
            ..color = AppTheme.navy
            ..strokeWidth = 5,
        );
      } else {
        _drawDots(canvas, path);
      }
    }
  }

  void _drawDots(Canvas canvas, Path path) {
    final dot = Paint()
      ..isAntiAlias = true
      ..color = AppTheme.navy;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) canvas.drawCircle(tangent.position, 2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.reached != reached || old.stops.last != stops.last;
}
