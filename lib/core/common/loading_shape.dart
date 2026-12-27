import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// A soft gray shape shown where content is still loading.
class LoadingShape extends StatelessWidget {
  const LoadingShape({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppTheme.cardRadius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.inputFill,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
