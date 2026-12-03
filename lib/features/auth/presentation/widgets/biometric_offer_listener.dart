import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Pregunta "¿Activar el inicio con huella o rostro?" cuando
/// [BiometricOfferViewModel] lo indica, y avisa el resultado.
class BiometricOfferListener extends StatelessWidget {
  const BiometricOfferListener({required this.child, this.waitFor, super.key});

  final Widget child;

  /// Lo que hay que esperar antes de preguntar (p. ej. que se responda el
  /// permiso de ubicación), para no encimar dos diálogos. Recibe un
  /// `context` debajo de los proveedores.
  final Future<void> Function(BuildContext context)? waitFor;

  @override
  Widget build(BuildContext context) =>
      BlocListener<BiometricOfferViewModel, BiometricOfferState>(
        listenWhen: (a, b) => a != b,
        listener: (context, state) async {
          final messenger = ScaffoldMessenger.of(context);
          final l10n = context.l10n;
          switch (state) {
            case BiometricOfferState(status: BiometricOfferStatus.offer):
              await waitFor?.call(context);
              if (context.mounted) await _ask(context);
            case BiometricOfferState(status: BiometricOfferStatus.enabled):
              messenger.showAppSnackBar(
                content: Text(l10n.profileBiometricEnabled),
              );
            case BiometricOfferState(error: final failure?):
              messenger.showAppSnackBar(content: Text(l10n.failure(failure)));
            default:
              break;
          }
        },
        child: child,
      );

  Future<void> _ask(BuildContext context) async {
    final l10n = context.l10n;
    final viewModel = context.read<BiometricOfferViewModel>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.fingerprint),
        title: Text(l10n.biometricOfferTitle),
        content: Text(l10n.biometricOfferMessage),
        actions: [
          TextButton(
            key: const Key('biometric_offer_decline'),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.biometricOfferDecline),
          ),
          FilledButton(
            key: const Key('biometric_offer_accept'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.biometricOfferAccept),
          ),
        ],
      ),
    );
    switch (accepted) {
      case true:
        await viewModel.accept(reason: l10n.biometricEnableReason);
      case false:
        await viewModel.decline();
      case null:
        viewModel.dismiss();
    }
  }
}
