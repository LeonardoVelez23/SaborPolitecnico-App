import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/linked_providers_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Perfil → Google vinculado, con "Desvincular" si le queda otra forma de
/// entrar (RF-51, RN-33). No muestra nada si no hay proveedores vinculados
/// o si el servidor no lo informa.
class LinkedProvidersTile extends StatelessWidget {
  const LinkedProvidersTile({super.key});

  Future<void> _confirmUnlink(
    BuildContext context,
    SocialProvider provider,
  ) async {
    final viewModel = context.read<LinkedProvidersViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.linkedProviderUnlinkTitle),
        content: Text(context.l10n.linkedProviderUnlinkMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            key: const Key('linked_unlink_confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.linkedProviderUnlink),
          ),
        ],
      ),
    );
    if (confirmed == true) await viewModel.unlink(provider);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<LinkedProvidersViewModel, LinkedProvidersState>(
        listenWhen: (a, b) =>
            (b.error != null && a.error != b.error) ||
            (a.unlinking != null &&
                b.unlinking == null &&
                b.error == null &&
                (b.linked?.providers.length ?? 0) <
                    (a.linked?.providers.length ?? 0)),
        listener: (context, state) {
          final message = state.error != null
              ? context.l10n.failure(state.error!)
              : context.l10n.linkedProviderUnlinked;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showAppSnackBar(content: Text(message));
        },
        builder: (context, state) {
          final linked = state.linked;
          if (linked == null || linked.providers.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            children: [
              for (final provider in linked.providers)
                ListTile(
                  key: Key('linked_${provider.api}'),
                  leading: ExcludeSemantics(
                    child: SvgPicture.asset(
                      AppAssets.googleLogo,
                      width: 24,
                      height: 24,
                    ),
                  ),
                  title: Text(context.l10n.linkedProviderGoogle),
                  subtitle: Text(
                    linked.canUnlink(provider)
                        ? context.l10n.linkedProviderLinked
                        : context.l10n.linkedProviderUnlinkNeedsPassword,
                  ),
                  trailing: linked.canUnlink(provider)
                      ? state.unlinking == provider
                            ? const SizedBox.square(
                                dimension: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : TextButton(
                                key: Key('linked_unlink_${provider.api}'),
                                onPressed: state.unlinking == null
                                    ? () => _confirmUnlink(context, provider)
                                    : null,
                                child: Text(context.l10n.linkedProviderUnlink),
                              )
                      : null,
                ),
            ],
          );
        },
      );
}
