import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';

/// Interruptor "Ingresar con huella o rostro" (va en Perfil).
class BiometricSettingTile extends StatelessWidget {
  const BiometricSettingTile({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BiometricSettingsViewModel, BiometricSettingsState>(
        listenWhen: (a, b) => a.changed != b.changed || a.error != b.error,
        listener: (context, state) {
          final l10n = context.l10n;
          final message = switch (state.error) {
            final failure? => l10n.failure(failure),
            null =>
              state.enabled
                  ? l10n.profileBiometricEnabled
                  : l10n.profileBiometricDisabled,
          };
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        builder: (context, state) {
          final l10n = context.l10n;
          if (state.loading) return const SizedBox.shrink();
          return SwitchListTile(
            key: const Key('profile_biometric'),
            secondary: const Icon(Icons.fingerprint),
            title: Text(l10n.profileBiometric),
            subtitle: Text(
              state.available
                  ? l10n.profileBiometricSubtitle
                  : l10n.profileBiometricUnavailable,
            ),
            value: state.enabled,
            onChanged: state.available && !state.busy
                ? (value) => context
                      .read<BiometricSettingsViewModel>()
                      .setEnabled(value, reason: l10n.biometricEnableReason)
                : null,
          );
        },
      );
}
