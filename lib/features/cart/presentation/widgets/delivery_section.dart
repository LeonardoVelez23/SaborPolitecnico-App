import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/money.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_state.dart';
import 'package:sabor_politecnico/shared/widgets/clock_time.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';

/// Sección de entrega a domicilio en el carrito: dirección seleccionada,
/// acceso a «Agregar dirección», estado de pausa/cierre y resultado de la
/// cotización. No importa el feature `addresses`: recibe [DeliveryAddress]
/// compartida y callbacks armados desde `lib/app/`.
class DeliverySection extends StatelessWidget {
  const DeliverySection({
    required this.addresses,
    required this.quoteState,
    required this.pickupInfo,
    required this.now,
    required this.enabled,
    required this.onSelectAddress,
    required this.onRetryQuote,
    this.addressesLoading = false,
    this.addressesError,
    this.onReloadAddresses,
    this.onAddAddress,
    this.canAddAddress = true,
    super.key,
  });

  final List<DeliveryAddress> addresses;
  final bool addressesLoading;
  final Failure? addressesError;
  final VoidCallback? onReloadAddresses;
  final DeliveryQuoteState quoteState;
  final PickupInfo pickupInfo;
  final DateTime now;
  final bool enabled;
  final ValueChanged<int> onSelectAddress;
  final VoidCallback onRetryQuote;
  final Future<void> Function()? onAddAddress;
  final bool canAddAddress;

  DeliveryAddress? get _selected => quoteState.addressId == null
      ? null
      : addresses.where((a) => a.id == quoteState.addressId).firstOrNull;

  Future<void> _openAddressPicker(BuildContext context) async {
    final chosen = await showModalBottomSheet<_AddressSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _AddressPickerSheet(
        addresses: addresses,
        selectedId: quoteState.addressId,
        canAddAddress: canAddAddress && onAddAddress != null,
      ),
    );
    switch (chosen) {
      case _PickedAddress(:final id):
        onSelectAddress(id);
      case _AddNewAddress():
        await onAddAddress?.call();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final selected = _selected;
    final quote = quoteState.quote;

    return Column(
      key: const Key('cart_delivery_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!pickupInfo.isOpenNow) ...[
          InfoBanner(
            key: const Key('cart_delivery_closed'),
            message: l10n.cartDeliveryClosedNow,
          ),
          const SizedBox(height: 12),
        ] else if (pickupInfo.isPausedAt(now)) ...[
          InfoBanner(
            key: const Key('cart_delivery_paused'),
            message: l10n.cartDeliveryPausedNow(
              clockTime(context, pickupInfo.pausedUntil!),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(l10n.cartDeliveryAddressTitle, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        if (addressesLoading && addresses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (addressesError != null && addresses.isEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErrorBanner(message: l10n.failure(addressesError!)),
              if (onReloadAddresses != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: enabled ? onReloadAddresses : null,
                    child: Text(l10n.retry),
                  ),
                ),
              ],
            ],
          )
        else if (addresses.isEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgTertiary,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: colors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.cartDeliveryAddressEmpty,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (onAddAddress != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: const Key('cart_add_address'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: enabled ? onAddAddress : null,
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: Text(l10n.addressesAdd),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
        else ...[
          DecoratedBox(
            key: const Key('cart_address_selector'),
            decoration: BoxDecoration(
              color: colors.bgPrimary,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: colors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: enabled ? () => _openAddressPicker(context) : null,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: colors.accentLight),
                    const SizedBox(width: 10),
                    Expanded(
                      child: selected == null
                          ? Text(
                              l10n.cartDeliveryAddressSelect,
                              style: textTheme.bodyMedium,
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selected.alias,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  selected.calle,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                if (selected.referencia case final ref?)
                                  Text(
                                    ref,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      selected == null
                          ? l10n.cartDeliveryAddressSelect
                          : l10n.cartDeliveryAddressChange,
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onAddAddress != null && canAddAddress) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('cart_add_address'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: enabled ? onAddAddress : null,
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: Text(l10n.addressesAdd),
              ),
            ),
          ],
        ],
        if (quoteState.isLoading) ...[
          const SizedBox(height: 8),
          Row(
            key: const Key('cart_quote_loading'),
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.cartDeliveryQuoting,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ] else if (quoteState.status == DeliveryQuoteStatus.failure &&
            quoteState.error != null) ...[
          const SizedBox(height: 8),
          ErrorBanner(
            key: const Key('cart_quote_error'),
            message: l10n.failure(quoteState.error!),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('cart_quote_retry'),
              onPressed: enabled ? onRetryQuote : null,
              child: Text(l10n.retry),
            ),
          ),
        ] else if (quoteState.status == DeliveryQuoteStatus.ready &&
            quote != null &&
            !quote.disponible) ...[
          const SizedBox(height: 8),
          ErrorBanner(
            key: const Key('cart_delivery_unavailable'),
            message: _unavailableMessage(l10n, quote),
          ),
        ],
      ],
    );
  }

  static String _unavailableMessage(
    AppLocalizations l10n,
    DeliveryQuote quote,
  ) => switch (quote.motivo) {
    DeliveryUnavailableReason.envioNoDisponible => l10n.cartDeliveryNoService,
    DeliveryUnavailableReason.fueraDeCobertura =>
      quote.distanciaKm == null
          ? l10n.cartDeliveryOutOfRangePlain
          : l10n.cartDeliveryOutOfRange(
              NumberFormat.decimalPatternDigits(
                locale: l10n.localeName,
                decimalDigits: 1,
              ).format(quote.distanciaKm),
            ),
    DeliveryUnavailableReason.minimoNoAlcanzado =>
      l10n.cartDeliveryBelowMinimum(
        formatMoney(quote.missingForMinimum),
        formatMoney(quote.minimo),
      ),
    DeliveryUnavailableReason.unknown || null => l10n.cartDeliveryUnavailable,
  };
}

sealed class _AddressSheetResult {
  const _AddressSheetResult();
}

final class _PickedAddress extends _AddressSheetResult {
  const _PickedAddress(this.id);

  final int id;
}

final class _AddNewAddress extends _AddressSheetResult {
  const _AddNewAddress();
}

class _AddressPickerSheet extends StatelessWidget {
  const _AddressPickerSheet({
    required this.addresses,
    required this.selectedId,
    required this.canAddAddress,
  });

  final List<DeliveryAddress> addresses;
  final int? selectedId;
  final bool canAddAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cartDeliveryAddressSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final address in addresses)
              ListTile(
                key: Key('address_option_${address.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  address.id == selectedId
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: address.id == selectedId
                      ? colors.accent
                      : colors.textMuted,
                ),
                title: Text(address.alias),
                subtitle: Text(
                  [
                    address.calle,
                    if (address.referencia != null) address.referencia!,
                  ].join(' · '),
                ),
                onTap: () =>
                    Navigator.of(context).pop(_PickedAddress(address.id)),
              ),
            if (canAddAddress) ...[
              const Divider(),
              ListTile(
                key: const Key('address_sheet_add'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.add_location_alt_outlined),
                title: Text(l10n.addressesAdd),
                onTap: () => Navigator.of(context).pop(const _AddNewAddress()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
