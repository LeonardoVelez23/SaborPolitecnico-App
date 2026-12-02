import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';

/// Separador "o" y los botones "Continuar con Google" (RF-49), en el login
/// (debajo del formulario) y en el registro (arriba, con [dividerBelow]).
/// Si el proveedor pide completar el registro o vincular la cuenta, abre
/// esa pantalla. Sin proveedores no muestra nada.
class SocialSignInSection extends StatelessWidget {
  const SocialSignInSection({
    this.dividerBelow = false,
    this.enabled = true,
    super.key,
  });

  final bool dividerBelow;

  /// `false` mientras el formulario de al lado está enviando.
  final bool enabled;

  void _openNext(BuildContext context, SocialLoginState state) {
    final next = state.next;
    context.read<SocialLoginViewModel>().consumeNext();
    switch (next) {
      case SocialNeedsRegistration(:final profile):
        context.push(AppRoutes.completeRegistration, extra: profile);
      case SocialNeedsLink(:final correo):
        context.push(AppRoutes.linkAccount, extra: correo);
      case _:
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SocialLoginViewModel, SocialLoginState>(
        listenWhen: (a, b) => b.next != null && a.next != b.next,
        listener: _openNext,
        builder: (context, state) {
          if (state.providers.isEmpty) return const SizedBox.shrink();
          final viewModel = context.read<SocialLoginViewModel>();
          final divider = _OrDivider(key: const Key('social_or'));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!dividerBelow) ...[divider, const SizedBox(height: 16)],
              if (state.error case final failure?) ...[
                ErrorBanner(
                  key: const Key('social_error'),
                  message: context.l10n.failure(failure),
                ),
                const SizedBox(height: 12),
              ],
              for (final provider in state.providers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SocialProviderButton(
                    provider: provider,
                    busy: state.busy == provider,
                    onPressed: enabled && !state.isBusy
                        ? () => viewModel.signIn(provider)
                        : null,
                  ),
                ),
              if (dividerBelow) ...[const SizedBox(height: 8), divider],
            ],
          );
        },
      );
}

/// Botón "Continuar con Google" según las pautas de marca de Google: logo
/// "G" oficial a color, texto del proveedor y fondo neutro. 48 dp de alto.
class SocialProviderButton extends StatelessWidget {
  const SocialProviderButton({
    required this.provider,
    required this.onPressed,
    this.busy = false,
    super.key,
  });

  final SocialProvider provider;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, logo) = switch (provider) {
      SocialProvider.google => (
        context.l10n.socialContinueWithGoogle,
        SvgPicture.asset(AppAssets.googleLogo, width: 20, height: 20),
      ),
    };
    return OutlinedButton(
      key: Key('social_${provider.api}'),
      onPressed: busy ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: colors.bgSecondary,
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.borderStrong),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            ExcludeSemantics(child: logo),
          const SizedBox(width: 12),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            context.l10n.loginOr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    ),
  );
}
