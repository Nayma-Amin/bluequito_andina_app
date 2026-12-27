import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// Order progress along the gold curve from the catalog cover. The part
/// already done is gold. Made for a navy background.
class OrderTrail extends StatelessWidget {
  const OrderTrail({super.key, required this.order});

  final Order order;

  static const double _markerSize = 36;
  static const double _thickness = 12;

  /// Space for the names and dates under the lowest stop.
  static const double _labelSpace = 84;

  /// Center of each stop, as a fraction of the width.
  static const _stops = [.125, .375, .625, .875];

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final curve = CoverCurve(edge: topInset + 168, lowest: topInset + 240);
    // A delivered order has no part left to travel.
    final reached = order.status == OrderStatus.delivered
        ? 1.0
        : _stops[order.status.index];

    return Semantics(
      label: 'Estado del pedido: ${order.status.label}',
      excludeSemantics: true,
      child: SizedBox(
        height: curve.lowest + _labelSpace,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              children: [
                CoverPhoto(
                  curve: curve,
                  thickness: 0,
                  alignment: const Alignment(0, -.8),
                ),
                if (reached < 1)
                  _track(
                    curve,
                    from: reached,
                    to: 1,
                    child: const ColoredBox(color: AppTheme.trackPending),
                  ),
                _track(curve, from: 0, to: reached, child: const GoldFoil()),
                for (final step in OrderStatus.values) ...[
                  _marker(step, curve.pointAt(_stops[step.index], width)),
                  _label(step, curve.pointAt(_stops[step.index], width), width),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _track(
    CoverCurve curve, {
    required double from,
    required double to,
    required Widget child,
  }) {
    return Positioned.fill(
      child: ClipPath(
        clipper: _TrackClipper(curve: curve, from: from, to: to),
        child: child,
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
          color: isReached ? AppTheme.gold : Colors.white,
          border: Border.all(color: AppTheme.navy, width: 3),
        ),
        child: isReached
            ? AppIcon(isMoving ? AssetConst.truck : AssetConst.check, size: 18)
            : null,
      ),
    );
  }

  Widget _label(OrderStatus step, Offset at, double width) {
    final isReached = step.index <= order.status.index;
    // Each stop has a quarter of the width, minus a small gap.
    final labelWidth = width / 4 - 2;
    // Slightly smaller on narrow phones, so the four labels fit side by side.
    final fontSize = 12.5 * math.min(1, width / 390);
    final date = order.dateOf(step);
    final detail = date != null
        ? Formatters.shortDate(date)
        : step.index == order.status.index + 1
        ? 'Próximo paso'
        : 'Pendiente';
    return Positioned(
      left: at.dx - labelWidth / 2,
      top: at.dy + _markerSize / 2 + 7,
      width: labelWidth,
      child: Column(
        children: [
          Text(
            step.shortLabel,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: AppTextStyles.label.copyWith(
              fontSize: fontSize,
              color: isReached ? AppTheme.gold : Colors.white,
            ),
          ),
          Text(
            detail,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: fontSize - .5,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackClipper extends CustomClipper<Path> {
  const _TrackClipper({
    required this.curve,
    required this.from,
    required this.to,
  });

  final CoverCurve curve;
  final double from;
  final double to;

  @override
  Path getClip(Size size) => curve.track(
    size.width,
    OrderTrail._thickness,
    from: from,
    to: to,
  );

  @override
  bool shouldReclip(_TrackClipper oldClipper) =>
      oldClipper.curve != curve ||
      oldClipper.from != from ||
      oldClipper.to != to;
}
