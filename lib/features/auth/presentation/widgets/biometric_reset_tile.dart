import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// "Restablecer huella o rostro" (va en Perfil). Solo aparece si el
/// teléfono tiene huella o rostro; pide confirmar antes de restablecer.
class BiometricResetTile extends StatelessWidget {
  const BiometricResetTile({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BiometricSettingsViewModel, BiometricSettingsState>(
        listenWhen: (a, b) => a.resets != b.resets || a.error != b.error,
        listener: (context, state) {
          final l10n = context.l10n;
          final message = switch (state.error) {
            final failure? => l10n.failure(failure),
            null => l10n.profileBiometricResetDone,
          };
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showAppSnackBar(content: Text(message));
        },
        builder: (context, state) {
          final l10n = context.l10n;
          if (state.loading || !state.available) {
            return const SizedBox.shrink();
          }
          return ListTile(
            key: const Key('profile_biometric_reset'),
            leading: const Icon(Icons.fingerprint),
            title: Text(l10n.profileBiometricReset),
            subtitle: Text(l10n.profileBiometricResetSubtitle),
            enabled: !state.busy,
            onTap: () => _confirm(context),
          );
        },
      );

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final viewModel = context.read<BiometricSettingsViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.profileBiometricResetTitle),
        content: Text(l10n.profileBiometricResetMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('profile_biometric_reset_confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.profileBiometricResetConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) await viewModel.reset();
  }
}
