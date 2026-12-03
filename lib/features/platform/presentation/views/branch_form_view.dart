import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/platform_form_rules.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/location_picker.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_form_page.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_text_field.dart';

/// Agregar una sucursal: datos, ubicación en el mapa (toque o GPS) y
/// coordenadas editables. La ubicación es opcional y no se guarda en el
/// teléfono: solo viaja al crear la sucursal.
class BranchFormView extends StatefulWidget {
  const BranchFormView({
    required this.onSaved,
    required this.locationProvider,
    required this.openUrl,
    this.tileProvider,
    super.key,
  });

  final ValueChanged<PlatformBranch> onSaved;
  final LocationProvider locationProvider;
  final Future<bool> Function(Uri url) openUrl;
  final TileProvider? tileProvider;

  @override
  State<BranchFormView> createState() => _BranchFormViewState();
}

class _BranchFormViewState extends State<BranchFormView> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  late final _controllers = [_name, _address, _phone, _latitude, _longitude];
  late final Listenable _changes = Listenable.merge(_controllers);

  StreamSubscription<GeoPoint>? _refining;
  bool _locating = false;
  bool _locationFailed = false;

  @override
  void initState() {
    super.initState();
    _latitude.addListener(_onCoordinates);
    _longitude.addListener(_onCoordinates);
  }

  @override
  void dispose() {
    unawaited(_refining?.cancel());
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onCoordinates() => setState(() {});

  bool _dirty() => _controllers.any((c) => c.text.isNotEmpty);

  /// Punto de los campos, si los dos son válidos.
  GeoPoint? get _point {
    if (PlatformFormRules.latitude(_latitude.text) != null ||
        PlatformFormRules.longitude(_longitude.text) != null) {
      return null;
    }
    final lat = PlatformFormRules.parseCoordinate(_latitude.text);
    final lng = PlatformFormRules.parseCoordinate(_longitude.text);
    return lat == null || lng == null ? null : GeoPoint(lat, lng);
  }

  void _setPoint(GeoPoint point) {
    final viewModel = context.read<BranchFormViewModel>();
    _latitude.text = point.latitude.toStringAsFixed(6);
    _longitude.text = point.longitude.toStringAsFixed(6);
    viewModel
      ..edited(BranchField.latitude)
      ..edited(BranchField.longitude);
  }

  void _pickOnMap(GeoPoint point) {
    // Si la persona fija el punto a mano, el GPS deja de moverlo.
    unawaited(_refining?.cancel());
    _refining = null;
    _setPoint(point);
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
    _setPoint(here);
    setState(() => _locating = false);
    // Lecturas cada vez más precisas (GPS) hasta que se asienta.
    _refining = widget.locationProvider.refinedPositions().listen((p) {
      if (mounted) _setPoint(p);
    });
  }

  void _submit() => context.read<BranchFormViewModel>().submit(
    name: _name.text,
    address: _address.text,
    phone: _phone.text,
    latitude: _latitude.text,
    longitude: _longitude.text,
  );

  Widget _coordinateField(
    PlatformFormState<BranchField, PlatformBranch> state,
    BranchField field,
    TextEditingController controller,
    String label,
  ) {
    final code = state.errors[field];
    return PlatformTextField(
      key: Key('field_${field.name}'),
      controller: controller,
      label: label,
      enabled: !state.busy,
      errorText: code == null ? null : context.l10n.message(code),
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      textInputAction: field == BranchField.latitude
          ? TextInputAction.next
          : TextInputAction.done,
      onChanged: (_) {
        // Escribir a mano detiene el ajuste automático del GPS.
        unawaited(_refining?.cancel());
        _refining = null;
        context.read<BranchFormViewModel>().edited(field);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final viewModel = context.read<BranchFormViewModel>();
    return BlocConsumer<
      BranchFormViewModel,
      PlatformFormState<BranchField, PlatformBranch>
    >(
      listenWhen: (before, after) =>
          before.saved != after.saved && after.saved != null,
      listener: (context, state) => widget.onSaved(state.saved!),
      builder: (context, state) {
        String? error(BranchField field) {
          final code = state.errors[field];
          return code == null ? null : l10n.message(code);
        }

        return PlatformFormPage(
          title: l10n.platformBranchFormTitle,
          submitLabel: l10n.platformBranchFormCreate,
          changes: _changes,
          isDirty: _dirty,
          busy: state.busy,
          saved: state.saved != null,
          failure: state.failure,
          onSubmit: _submit,
          children: [
            PlatformTextField(
              key: const Key('field_name'),
              controller: _name,
              label: l10n.platformBranchFormName,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(BranchField.name),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => viewModel.edited(BranchField.name),
            ),
            PlatformTextField(
              key: const Key('field_address'),
              controller: _address,
              label: l10n.platformBranchFormAddress,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(BranchField.address),
              textCapitalization: TextCapitalization.sentences,
              autofillHints: const [AutofillHints.fullStreetAddress],
              onChanged: (_) => viewModel.edited(BranchField.address),
            ),
            PlatformTextField(
              key: const Key('field_phone'),
              controller: _phone,
              label: l10n.platformBranchFormPhone,
              enabled: !state.busy,
              errorText: error(BranchField.phone),
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              onChanged: (_) => viewModel.edited(BranchField.phone),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.platformLocationTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.platformLocationHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                LocationPicker(
                  point: _point,
                  onPick: state.busy ? (_) {} : _pickOnMap,
                  openUrl: widget.openUrl,
                  tileProvider: widget.tileProvider,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const Key('use_my_location'),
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
                      key: const Key('location_unavailable'),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.danger,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, box) {
                    final latitude = _coordinateField(
                      state,
                      BranchField.latitude,
                      _latitude,
                      l10n.platformLocationLatitude,
                    );
                    final longitude = _coordinateField(
                      state,
                      BranchField.longitude,
                      _longitude,
                      l10n.platformLocationLongitude,
                    );
                    // Lado a lado solo si caben con letra normal; con letra
                    // grande o pantalla angosta van una bajo otra.
                    final sideBySide =
                        box.maxWidth >= 360 &&
                        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
                    return sideBySide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: latitude),
                              const SizedBox(width: 12),
                              Expanded(child: longitude),
                            ],
                          )
                        : Column(
                            children: [
                              latitude,
                              const SizedBox(height: 16),
                              longitude,
                            ],
                          );
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
