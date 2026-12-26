import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/andes_photo.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// Order progress as a line along the mountain ridge, same as the website.
/// The part already done is yellow and the rest is a white dotted line.
class OrderTrail extends StatelessWidget {
  const OrderTrail({super.key, required this.order});

  final Order order;

  static const double height = 300;
  static const double _markerSize = 34;

  /// Center of each stop, as a fraction of the width.
  static const _stops = [.115, .36, .62, .865];

  /// The ridge in pixels of the photo, from left to right.
  static const _ridge = [
    Offset(0, 481), Offset(90, 512), Offset(150, 540), Offset(350, 515), //
    Offset(460, 485), Offset(560, 466), Offset(690, 482), Offset(800, 480),
    Offset(900, 482), Offset(1030, 455), Offset(1120, 478), Offset(1200, 496),
    Offset(1300, 476), Offset(1430, 498), Offset(1480, 510), Offset(1650, 496),
    Offset(1780, 514), Offset(1880, 470), Offset(2000, 434),
  ];

  /// Same scale and position that [BoxFit.cover] gives the centered photo.
  static List<Offset> _ridgeIn(Size box) {
    const image = AndesPhoto.imageSize;
    final scale = math.max(
      box.width / image.width,
      box.height / image.height,
    );
    final origin = Offset(
      (box.width - image.width * scale) / 2,
      (box.height - image.height * scale) / 2,
    );
    return [for (final point in _ridge) origin + point * scale];
  }

  static Offset _pointAt(List<Offset> ridge, double x) {
    for (var i = 1; i < ridge.length; i++) {
      final a = ridge[i - 1];
      final b = ridge[i];
      if (x <= b.dx) return Offset.lerp(a, b, (x - a.dx) / (b.dx - a.dx))!;
    }
    return ridge.last;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Estado del pedido: ${order.status.label}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final ridge = _ridgeIn(constraints.biggest);
            final stops = [for (final x in _stops) _pointAt(ridge, x * width)];
            return Stack(
              children: [
                // The sky blends into the white area above it.
                const Positioned.fill(child: AndesPhoto(fadeTop: .42)),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrailPainter(
                      ridge: ridge,
                      // A delivered order has no part left to travel.
                      current: order.status == OrderStatus.delivered
                          ? ridge.last
                          : stops[order.status.index],
                    ),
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
    final isReached = step.index <= order.status.index;
    final isMoving = step == order.status && step == OrderStatus.onTheWay;
    return Positioned(
      left: at.dx - _markerSize / 2,
      top: at.dy - _markerSize / 2,
      child: Container(
        width: _markerSize,
        height: _markerSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isReached ? AppTheme.yellow : Colors.white,
          border: Border.all(
            color: isReached ? AppTheme.navy : AppTheme.switchOff,
            width: 3,
          ),
        ),
        child: isReached
            ? AppIcon(isMoving ? AssetConst.truck : AssetConst.check, size: 17)
            : null,
      ),
    );
  }

  Widget _label(OrderStatus step, Offset at, double width) {
    // Slightly smaller on narrow phones, so the four labels fit side by side.
    final fontSize = 12.5 * math.min(1, width / 390);
    final date = order.dateOf(step);
    final detail = date != null
        ? Formatters.shortDate(date)
        : step.index == order.status.index + 1
        ? 'Próximo paso'
        : 'Pendiente';
    return Positioned(
      left: at.dx,
      top: at.dy - _markerSize / 2 - 7,
      child: FractionalTranslation(
        translation: const Offset(-.5, -1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.shadow,
                offset: Offset(0, 3),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                step.label,
                textScaler: TextScaler.noScaling,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              Text(
                detail,
                textScaler: TextScaler.noScaling,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: fontSize - .5,
                  height: 1.25,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({required this.ridge, required this.current});

  final List<Offset> ridge;

  /// Where the yellow part ends.
  final Offset current;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);

    final done = Path()..moveTo(ridge.first.dx, ridge.first.dy);
    final pending = Path()..moveTo(current.dx, current.dy);
    for (final point in ridge.skip(1)) {
      (point.dx < current.dx ? done : pending).lineTo(point.dx, point.dy);
    }
    done.lineTo(current.dx, current.dy);

    final dot = Paint()
      ..isAntiAlias = true
      ..color = Colors.white;
    for (final metric in pending.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent != null) canvas.drawCircle(tangent.position, 2.5, dot);
      }
    }
    canvas.drawPath(
      done,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 7
        ..color = AppTheme.yellow,
    );
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.current != current || old.ridge.last != ridge.last;
}
