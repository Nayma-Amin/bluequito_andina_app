import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/data/cart_store.dart';
import 'package:bluequito_andina_app/features/cart/model/saved_cart.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/confirm_sheet.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/edit_sheet.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/profile_tile.dart';
import 'package:bluequito_andina_app/features/settings/presentation/open_whatsapp.dart';

/// Screen 10. Profile and settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _avatarSize = 96.0;

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final cartStore = ref.read(cartStoreProvider);
    final isDeleted = await showConfirmSheet(
      context,
      title: '¿Eliminar tu cuenta?',
      message:
          'Perderás tu cuenta, tus datos y tu historial de pedidos. '
          'No podrás deshacerlo.',
      confirmLabel: 'Eliminar mi cuenta',
      isDanger: true,
      onConfirm: ref.read(authProvider.notifier).deleteAccount,
    );
    if (!isDeleted) return;
    cartStore.write(const SavedCart());
    if (context.mounted) context.go(Routes.welcome);
    ToastManager.show('Eliminamos tu cuenta');
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authProvider.notifier);
    final cartStore = ref.read(cartStoreProvider);
    final isSure = await showConfirmSheet(
      context,
      title: '¿Cerrar tu sesión?',
      message: 'Podrás ingresar otra vez cuando quieras.',
      confirmLabel: 'Cerrar sesión',
    );
    if (!isSure || !context.mounted) return;
    context.go(Routes.welcome);
    auth.logout();
    cartStore.write(const SavedCart());
  }

  Future<void> _save(Future<void> change) async {
    try {
      await change;
    } on ApiException catch (error) {
      ToastManager.show(error.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) return const _GuestProfile();

    final auth = ref.read(authProvider.notifier);
    // The picture sits on the middle of the gold curve.
    final avatarTop = CoverHeader.curveOf(context).lowest - 42;

    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Stack(
          children: [
            const CoverHeader(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                avatarTop + _avatarSize + 8,
                22,
                BottomNavBar.spaceBelow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Center(
                    child: Text(user.email, style: AppTextStyles.bodyMedium),
                  ),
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
                    onChanged: (value) => _save(auth.setOrderAlerts(value)),
                  ),
                  ProfileTile(
                    icon: AssetConst.tag,
                    title: 'Ofertas',
                    subtitle: 'Promociones especiales',
                    value: user.offerAlerts,
                    onChanged: (value) => _save(auth.setOfferAlerts(value)),
                  ),
                  ProfileTile(
                    icon: AssetConst.chat,
                    title: 'Ayuda por WhatsApp',
                    subtitle: 'Habla con andina',
                    onTap: () =>
                        openWhatsApp(context, ref, message: 'Hola, necesito ayuda.'),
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
                    onTap: () => _logout(context, ref),
                  ),
                  ProfileTile(
                    icon: AssetConst.trash,
                    title: 'Eliminar mi cuenta',
                    isDanger: true,
                    onTap: () => _deleteAccount(context, ref),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: avatarTop,
              child: Center(
                child: Container(
                  width: _avatarSize,
                  height: _avatarSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.navy,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                  child: Text(
                    user.initials,
                    style: AppTextStyles.display.copyWith(color: AppTheme.gold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a visitor without an account can open here.
class _GuestProfile extends ConsumerWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(bottom: BottomNavBar.spaceBelow(context)),
        children: [
          const CoverHeader(title: 'Perfil'),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const GuestPrompt(
                  title: 'Ingresa a tu cuenta',
                  message: 'Guarda tu dirección y sigue tus pedidos.',
                  next: Routes.profile,
                ),
                const SizedBox(height: 22),
                ProfileTile(
                  icon: AssetConst.chat,
                  title: 'Ayuda por WhatsApp',
                  subtitle: 'Habla con andina',
                  onTap: () =>
                      openWhatsApp(context, ref, message: 'Hola, necesito ayuda.'),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
