import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/photo_picker.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Perfil (RF-06): foto, datos, contraseña, privacidad, textos legales y
/// cerrar sesión.
class ProfileView extends StatelessWidget {
  const ProfileView({
    this.pickPhoto = pickProfilePhoto,
    this.biometricTile,
    this.notificationsTile,
    this.linkedProvidersTile,
    this.beforeLogout,
    super.key,
  });

  final PickPhoto pickPhoto;

  /// Interruptor del ingreso con huella o rostro (lo arma `app/router`).
  final Widget? biometricTile;

  /// Interruptor de los avisos del pedido (lo arma `app/router`).
  final Widget? notificationsTile;

  /// Formas de entrar: Google vinculado y desvincular (RF-51).
  final Widget? linkedProvidersTile;

  /// Se ejecuta antes de cerrar la sesión, con el JWT aún válido (p. ej.
  /// borrar el token de notificaciones del servidor).
  final Future<void> Function()? beforeLogout;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logout),
        content: Text(context.l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('profile_logout_confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.logout),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      final session = context.read<SessionCubit>();
      await beforeLogout?.call();
      await session.end();
    }
  }

  void _showMessage(BuildContext context, ProfileState state) {
    final l10n = context.l10n;
    final message = switch (state) {
      ProfileState(actionError: final error?) => l10n.failure(error),
      ProfileState(action: ProfileAction.photoUpdated) =>
        l10n.profilePhotoUpdated,
      ProfileState(action: ProfileAction.photoRemoved) =>
        l10n.profilePhotoRemoved,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    context.read<ProfileViewModel>().clearAction();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navProfile)),
    body: BlocListener<ProfileViewModel, ProfileState>(
      // Solo los avisos de la foto: la edición de datos muestra los suyos.
      listenWhen: (a, b) =>
          a.action != b.action &&
          (b.action == ProfileAction.photoUpdated ||
              b.action == ProfileAction.photoRemoved ||
              (b.actionError != null && a.isUploadingPhoto)),
      listener: _showMessage,
      child: RefreshIndicator(
        onRefresh: context.read<ProfileViewModel>().load,
        child: ListView(
          padding: context.centered(EdgeInsets.zero),
          children: [
            _Header(pickPhoto: pickPhoto),
            _SectionTitle(context.l10n.profileYourAccount),
            ListTile(
              key: const Key('profile_edit'),
              leading: const Icon(Icons.person_outline),
              title: Text(context.l10n.profileEditData),
              subtitle: Text(context.l10n.profileEditSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.editProfile),
            ),
            BlocSelector<ProfileViewModel, ProfileState, bool>(
              selector: (state) => state.profile?.hasPassword ?? true,
              builder: (context, hasPassword) => ListTile(
                key: const Key('profile_password'),
                leading: const Icon(Icons.lock_outline),
                title: Text(
                  hasPassword
                      ? context.l10n.profileChangePassword
                      : context.l10n.profileCreatePassword,
                ),
                subtitle: Text(
                  hasPassword
                      ? context.l10n.profileChangePasswordSubtitle
                      : context.l10n.profileCreatePasswordSubtitle,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.changePassword),
              ),
            ),
            ?linkedProvidersTile,
            ?biometricTile,
            ?notificationsTile,
            ListTile(
              key: const Key('profile_payments'),
              leading: const Icon(Icons.receipt_outlined),
              title: Text(context.l10n.paymentsTitle),
              subtitle: Text(context.l10n.profilePaymentsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.payments),
            ),
            ListTile(
              key: const Key('profile_privacy'),
              leading: const Icon(Icons.shield_outlined),
              title: Text(context.l10n.profilePrivacy),
              subtitle: Text(context.l10n.profilePrivacySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.privacy),
            ),
            _SectionTitle(context.l10n.profileLegalInfo),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.l10n.legalTerms),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.legalDocument('terminos')),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.l10n.legalPrivacy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.legalDocument('privacidad')),
            ),
            // Autoría y licencia (CC BY / CC BY-SA) de las fotos de productos:
            // las licencias exigen mostrarlas (registradas en main.dart).
            ListTile(
              key: const Key('profile_licenses'),
              leading: const Icon(Icons.copyright_outlined),
              title: Text(context.l10n.profileLicenses),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: context.l10n.appTitle,
              ),
            ),
            const Divider(),
            ListTile(
              key: const Key('profile_logout'),
              leading: Icon(Icons.logout, color: context.colors.danger),
              title: Text(
                context.l10n.logout,
                style: TextStyle(color: context.colors.danger),
              ),
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
      ),
    ),
  );
}

enum _PhotoChoice { camera, gallery, remove }

/// Foto, nombre y correo. Tocar la foto abre las opciones.
class _Header extends StatelessWidget {
  const _Header({required this.pickPhoto});

  final PickPhoto pickPhoto;

  Future<void> _changePhoto(BuildContext context, bool hasPhoto) async {
    final viewModel = context.read<ProfileViewModel>();
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<_PhotoChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('photo_camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.profilePhotoTake),
              onTap: () => Navigator.pop(context, _PhotoChoice.camera),
            ),
            ListTile(
              key: const Key('photo_gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.profilePhotoChoose),
              onTap: () => Navigator.pop(context, _PhotoChoice.gallery),
            ),
            if (hasPhoto)
              ListTile(
                key: const Key('photo_remove'),
                leading: Icon(
                  Icons.delete_outline,
                  color: context.colors.danger,
                ),
                title: Text(
                  l10n.profilePhotoRemove,
                  style: TextStyle(color: context.colors.danger),
                ),
                onTap: () => Navigator.pop(context, _PhotoChoice.remove),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                l10n.profilePhotoHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    switch (choice) {
      case null:
        return;
      case _PhotoChoice.remove:
        await viewModel.removePhoto();
      case _PhotoChoice.camera || _PhotoChoice.gallery:
        final bytes = await pickPhoto(
          choice == _PhotoChoice.camera
              ? PhotoSource.camera
              : PhotoSource.gallery,
        );
        if (bytes != null) await viewModel.setPhoto(bytes);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileViewModel, ProfileState>(
        builder: (context, state) {
          final textTheme = Theme.of(context).textTheme;
          final profile = state.profile;
          if (profile == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: state.status == ProfileStatus.failure
                    ? Column(
                        children: [
                          Text(context.l10n.profileLoadError),
                          TextButton(
                            onPressed: context.read<ProfileViewModel>().load,
                            child: Text(context.l10n.retry),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Column(
              children: [
                Semantics(
                  button: true,
                  label: context.l10n.profileChangePhoto,
                  child: InkWell(
                    key: const Key('profile_avatar'),
                    customBorder: const CircleBorder(),
                    onTap: state.isUploadingPhoto
                        ? null
                        : () => _changePhoto(context, profile.hasPhoto),
                    child: Stack(
                      children: [
                        ProfileAvatar(
                          initials: profile.iniciales,
                          photo: state.photo,
                          busy: state.isUploadingPhoto,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: context.colors.accent,
                            child: Icon(
                              Icons.photo_camera,
                              size: 16,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.nombreCompleto,
                  key: const Key('profile_name'),
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  profile.correo,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: context.colors.textMuted),
    ),
  );
}
