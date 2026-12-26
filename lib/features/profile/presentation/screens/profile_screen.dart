import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/andes_photo.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/delete_account_sheet.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/edit_sheet.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/profile_tile.dart';

/// Screen 10. Profile and settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _avatarSize = 92.0;

  // TODO(auth): delete the account in the backend before leaving.
  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await confirmDeleteAccount(context);
    if (confirmed && context.mounted) context.go(Routes.welcome);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final auth = ref.read(authProvider.notifier);
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = topInset + 168;

    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: topInset,
              height: headerHeight - topInset + 40,
              child: const AndesPhoto(
                alignment: Alignment.topCenter,
                fadeTop: .4,
              ),
            ),
            Positioned(
              left: 24,
              top: topInset + 12,
              child: Text('Perfil', style: AppTextStyles.display),
            ),
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: headerHeight),
              padding: EdgeInsets.fromLTRB(
                24,
                _avatarSize / 2 + 8,
                24,
                BottomNavBar.spaceBelow(context),
              ),
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: AppTextStyles.title),
                  const SizedBox(height: 2),
                  Text(user.email, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 10),
                  ProfileTile(
                    icon: AssetConst.user,
                    title: 'Mis datos',
                    subtitle: 'Nombre y teléfono',
                    onTap: () => showDetailsSheet(context, ref),
                  ),
                  ProfileTile(
                    icon: AssetConst.pin,
                    title: 'Dirección de entrega',
                    subtitle: user.hasAddress
                        ? '${user.street}, ${user.city}'
                        : 'Agrega tu dirección',
                    onTap: () => showAddressSheet(context, ref),
                  ),
                  ProfileTile(
                    icon: AssetConst.bell,
                    title: 'Avisos de pedidos',
                    subtitle: 'Cambios de estado',
                    value: user.orderAlerts,
                    onChanged: auth.setOrderAlerts,
                  ),
                  ProfileTile(
                    icon: AssetConst.tag,
                    title: 'Ofertas',
                    subtitle: 'Promociones especiales',
                    value: user.offerAlerts,
                    onChanged: auth.setOfferAlerts,
                  ),
                  const ProfileTile(
                    icon: AssetConst.chat,
                    title: 'Ayuda por WhatsApp',
                    subtitle: 'Habla con andina',
                    onTap: ToastManager.whatsAppPending,
                  ),
                  ProfileTile(
                    icon: AssetConst.document,
                    title: 'Términos y condiciones',
                    subtitle: 'Uso, pedidos y pagos',
                    onTap: () => context.push(Routes.terms),
                  ),
                  ProfileTile(
                    icon: AssetConst.shield,
                    title: 'Política de privacidad',
                    subtitle: 'Cómo usamos tus datos',
                    onTap: () => context.push(Routes.privacy),
                  ),
                  ProfileTile(
                    icon: AssetConst.logout,
                    title: 'Cerrar sesión',
                    onTap: () => context.go(Routes.welcome),
                  ),
                  ProfileTile(
                    icon: AssetConst.trash,
                    title: 'Eliminar mi cuenta',
                    isDanger: true,
                    onTap: () => _deleteAccount(context),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              top: headerHeight - _avatarSize / 2,
              child: Container(
                width: _avatarSize,
                height: _avatarSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.yellow,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 6),
                ),
                child: Text(user.initials, style: AppTextStyles.display),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
