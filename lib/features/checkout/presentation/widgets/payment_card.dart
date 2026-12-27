import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Picture of the selected card.
// TODO(payment): the payment provider's own form will collect card details.
class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.holder});

  final String holder;

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.label.copyWith(color: Colors.white);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 196,
        width: double.infinity,
        child: MountainBackground(
          sky: AppTheme.navy,
          sun: const Sun(x: .84, y: 50, radius: 24),
          layers: const [
            RidgeLayer(top: 70, amplitude: 90, color: AppTheme.ridgeNavy),
            RidgeLayer(
              top: 110,
              amplitude: 80,
              color: AppTheme.ridgeBlue,
              shape: RidgeShape.hills,
            ),
            RidgeLayer(
              top: 150,
              amplitude: 50,
              color: AppTheme.gold,
              shape: RidgeShape.foothills,
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Crédito o débito', style: white),
                const SizedBox(height: 24),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '•••• •••• •••• 4242',
                    style: white.copyWith(fontSize: 20, letterSpacing: 1.6),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  holder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: white.copyWith(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
