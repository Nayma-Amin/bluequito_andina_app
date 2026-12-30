import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Picture of a card with the customer's name. Its text doesn't grow with the
/// phone's text size, because the card doesn't either.
class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.holder});

  final String holder;

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.label.copyWith(color: Colors.white);
    return MediaQuery.withNoTextScaling(
      child: ClipRRect(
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
                      '•••• •••• •••• ••••',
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
      ),
    );
  }
}
