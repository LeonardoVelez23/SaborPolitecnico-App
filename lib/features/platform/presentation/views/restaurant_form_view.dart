import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_form_page.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_text_field.dart';

/// Crear un restaurante o editar sus datos (nombre, RUC, teléfono, correo).
class RestaurantFormView extends StatefulWidget {
  const RestaurantFormView({required this.onSaved, this.initial, super.key});

  /// Restaurante a editar; sin él se crea uno nuevo.
  final Restaurant? initial;
  final ValueChanged<Restaurant> onSaved;

  @override
  State<RestaurantFormView> createState() => _RestaurantFormViewState();
}

class _RestaurantFormViewState extends State<RestaurantFormView> {
  late final _name = TextEditingController(text: widget.initial?.nombre);
  late final _ruc = TextEditingController(text: widget.initial?.ruc);
  late final _phone = TextEditingController(text: widget.initial?.telefono);
  late final _email = TextEditingController(text: widget.initial?.correo);

  late final _controllers = [_name, _ruc, _phone, _email];
  late final _initial = [for (final c in _controllers) c.text];
  late final Listenable _changes = Listenable.merge(_controllers);

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool _dirty() {
    for (var i = 0; i < _controllers.length; i++) {
      if (_controllers[i].text != _initial[i]) return true;
    }
    return false;
  }

  void _submit() => context.read<RestaurantFormViewModel>().submit(
    name: _name.text,
    ruc: _ruc.text,
    phone: _phone.text,
    email: _email.text,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<RestaurantFormViewModel>();
    return BlocConsumer<
      RestaurantFormViewModel,
      PlatformFormState<RestaurantField, Restaurant>
    >(
      listenWhen: (before, after) =>
          before.saved != after.saved && after.saved != null,
      listener: (context, state) => widget.onSaved(state.saved!),
      builder: (context, state) {
        String? error(RestaurantField field) {
          final code = state.errors[field];
          return code == null ? null : l10n.message(code);
        }

        return PlatformFormPage(
          title: viewModel.isEditing
              ? l10n.platformFormEditTitle
              : l10n.platformNewRestaurant,
          submitLabel: viewModel.isEditing
              ? l10n.platformFormSave
              : l10n.platformFormCreateRestaurant,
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
              label: l10n.platformFormName,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(RestaurantField.name),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => viewModel.edited(RestaurantField.name),
            ),
            PlatformTextField(
              key: const Key('field_ruc'),
              controller: _ruc,
              label: l10n.platformFormRuc,
              helperText: l10n.platformFormRucHelper,
              enabled: !state.busy,
              errorText: error(RestaurantField.ruc),
              keyboardType: TextInputType.number,
              onChanged: (_) => viewModel.edited(RestaurantField.ruc),
            ),
            PlatformTextField(
              key: const Key('field_phone'),
              controller: _phone,
              label: l10n.platformFormPhone,
              enabled: !state.busy,
              errorText: error(RestaurantField.phone),
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              onChanged: (_) => viewModel.edited(RestaurantField.phone),
            ),
            PlatformTextField(
              key: const Key('field_email'),
              controller: _email,
              label: l10n.platformFormEmail,
              enabled: !state.busy,
              errorText: error(RestaurantField.email),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => viewModel.edited(RestaurantField.email),
              onSubmitted: (_) => _submit(),
            ),
          ],
        );
      },
    );
  }
}
