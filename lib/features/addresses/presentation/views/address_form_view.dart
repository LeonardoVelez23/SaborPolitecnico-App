import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';
import 'package:sabor_politecnico/shared/widgets/location_picker.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Formulario para agregar o editar una dirección de entrega.
/// El mapa mantiene un pin fijo al centro; la ubicación elegida solo se envía
/// cuando el cliente pulsa guardar.
class AddressFormView extends StatefulWidget {
  const AddressFormView({
    required this.onSaved,
    required this.locationProvider,
    required this.openUrl,
    this.initial,
    this.tileProvider,
    this.mapController,
    super.key,
  });

  final DeliveryAddress? initial;
  final ValueChanged<DeliveryAddress> onSaved;
  final LocationProvider locationProvider;
  final Future<bool> Function(Uri url) openUrl;
  final TileProvider? tileProvider;
  final MapController? mapController;

  @override
  State<AddressFormView> createState() => _AddressFormViewState();
}

class _AddressFormViewState extends State<AddressFormView> {
  late final TextEditingController _alias = TextEditingController(
    text: widget.initial?.alias ?? '',
  );
  late final TextEditingController _street = TextEditingController(
    text: widget.initial?.calle ?? '',
  );
  late final TextEditingController _reference = TextEditingController(
    text: widget.initial?.referencia ?? '',
  );
  late GeoPoint _point =
      widget.initial?.location ??
      const GeoPoint(
        MapConstants.fallbackLatitude,
        MapConstants.fallbackLongitude,
      );

  StreamSubscription<GeoPoint>? _refining;
  bool _locating = false;
  bool _locationFailed = false;

  @override
  void dispose() {
    unawaited(_refining?.cancel());
    _alias.dispose();
    _street.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _pickOnMap(GeoPoint point) {
    // Si el cliente mueve el mapa a mano, el GPS deja de ajustarlo.
    unawaited(_refining?.cancel());
    _refining = null;
    setState(() {
      _point = point;
      _locationFailed = false;
    });
    context.read<AddressFormViewModel>().edited(AddressField.location);
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    unawaited(_refining?.cancel());
    setState(() {
      _locating = true;
      _locationFailed = false;
    });
    final here = await widget.locationProvider.currentPosition();
    if (!mounted) return;
    if (here == null) {
      setState(() {
        _locating = false;
        _locationFailed = true;
      });
      return;
    }
    setState(() {
      _point = here;
      _locating = false;
    });
    context.read<AddressFormViewModel>().edited(AddressField.location);
    _refining = widget.locationProvider.refinedPositions().listen((point) {
      if (mounted) setState(() => _point = point);
    });
  }

  void _submit() => context.read<AddressFormViewModel>().submit(
    alias: _alias.text,
    street: _street.text,
    reference: _reference.text,
    point: _point,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<AddressFormViewModel>();
    final isEditing = widget.initial != null || viewModel.isEditing;

    return BlocConsumer<AddressFormViewModel, AddressFormState>(
      listenWhen: (before, after) =>
          before.saved != after.saved && after.saved != null,
      listener: (context, state) => widget.onSaved(state.saved!),
      builder: (context, state) {
        String? error(AddressField field) {
          final code = state.errors[field];
          return code == null ? null : l10n.message(code);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isEditing ? l10n.addressFormEditTitle : l10n.addressFormNewTitle,
            ),
          ),
          body: ListView(
            padding: context.centered(
              const EdgeInsets.all(16),
              maxWidth: ContentWidth.form,
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              const RequiredFieldsLegend(),
              const SizedBox(height: 16),
              TextField(
                key: const Key('address_field_alias'),
                controller: _alias,
                enabled: !state.busy,
                maxLength: AddressRules.maxAliasLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: FieldLabel(l10n.addressFormAlias, isRequired: true),
                  errorText: error(AddressField.alias),
                ),
                onChanged: (_) => viewModel.edited(AddressField.alias),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('address_field_street'),
                controller: _street,
                enabled: !state.busy,
                maxLength: AddressRules.maxStreetLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.fullStreetAddress],
                decoration: InputDecoration(
                  label: FieldLabel(l10n.addressFormStreet, isRequired: true),
                  errorText: error(AddressField.street),
                ),
                onChanged: (_) => viewModel.edited(AddressField.street),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('address_field_reference'),
                controller: _reference,
                enabled: !state.busy,
                maxLength: AddressRules.maxReferenceLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  label: FieldLabel(l10n.addressFormReference),
                  hintText: l10n.addressFormReferenceHint,
                  errorText: error(AddressField.reference),
                ),
                onChanged: (_) => viewModel.edited(AddressField.reference),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.addressFormMapTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.addressFormMapHint,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              LocationPicker(
                mode: LocationPickerMode.centerPin,
                point: _point,
                onPick: state.busy ? (_) {} : _pickOnMap,
                openUrl: widget.openUrl,
                tileProvider: widget.tileProvider,
                mapController: widget.mapController,
                semanticLabel: l10n.addressFormMapSemantics,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: const Key('address_use_my_location'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: state.busy || _locating ? null : _useMyLocation,
                  icon: _locating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: Text(
                    _locating
                        ? l10n.platformLocationLocating
                        : l10n.platformLocationUseMine,
                  ),
                ),
              ),
              if (_locationFailed) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.platformLocationUnavailable,
                    key: const Key('address_location_unavailable'),
                    style: textTheme.bodySmall?.copyWith(color: colors.danger),
                  ),
                ),
              ],
              if (error(AddressField.location) case final locError?) ...[
                const SizedBox(height: 8),
                Text(
                  locError,
                  style: textTheme.bodySmall?.copyWith(color: colors.danger),
                ),
              ],
              const SizedBox(height: 12),
              InfoBanner(
                key: const Key('address_privacy_notice'),
                message: l10n.addressFormPrivacyNotice,
              ),
              const SizedBox(height: 16),
              if (state.failure case final failure?) ...[
                ErrorBanner(message: l10n.failure(failure)),
                const SizedBox(height: 16),
              ],
              BusyButton(
                key: const Key('address_form_submit'),
                label: isEditing
                    ? l10n.addressFormSaveChanges
                    : l10n.addressFormSave,
                busy: state.busy,
                onPressed: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
