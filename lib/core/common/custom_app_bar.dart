import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Goes back, or to Home when the screen was opened directly.
void goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.home);
  }
}

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
      child: _TitleRow(title: title, trailing: trailing),
    );
  }
}

/// Navy bar with a gold line below. It also covers the status bar, so the
/// screen must not add a top [SafeArea].
class NavyAppBar extends StatelessWidget {
  const NavyAppBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightStatusBar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: AppTheme.navy,
            padding: EdgeInsets.fromLTRB(18, topInset + 6, 18, 14),
            child: _TitleRow(title: title, onNavy: true),
          ),
          const SizedBox(height: 6, width: double.infinity, child: GoldFoil()),
        ],
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, this.trailing, this.onNavy = false});

  final String title;
  final Widget? trailing;
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final color = onNavy ? Colors.white : AppTheme.navy;
    return Row(
      children: [
        RoundIconButton(
          icon: AssetConst.back,
          label: 'Volver',
          background: onNavy ? AppTheme.onNavySoft : AppTheme.paleNavy,
          color: color,
          onTap: () => goBack(context),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(color: color),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
