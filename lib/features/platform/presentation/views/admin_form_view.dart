import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_form_page.dart';
import 'package:sabor_politecnico/features/platform/presentation/widgets/platform_text_field.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/password_requirements.dart';

/// Crear el administrador de un restaurante. El cargo es fijo (administrador
/// del restaurante) y se muestra, no se elige: `superadmin` no se ofrece.
class AdminFormView extends StatefulWidget {
  const AdminFormView({required this.onSaved, super.key});

  final ValueChanged<RestaurantAdmin> onSaved;

  @override
  State<AdminFormView> createState() => _AdminFormViewState();
}

class _AdminFormViewState extends State<AdminFormView> {
  final _identification = TextEditingController();
  final _names = TextEditingController();
  final _surnames = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  late final _controllers = [
    _identification,
    _names,
    _surnames,
    _email,
    _phone,
    _password,
  ];
  late final Listenable _changes = Listenable.merge(_controllers);

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool _dirty() => _controllers.any((c) => c.text.isNotEmpty);

  void _submit() => context.read<AdminFormViewModel>().submit(
    identification: _identification.text,
    names: _names.text,
    surnames: _surnames.text,
    email: _email.text,
    phone: _phone.text,
    password: _password.text,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<AdminFormViewModel>();
    return BlocConsumer<
      AdminFormViewModel,
      PlatformFormState<AdminField, RestaurantAdmin>
    >(
      listenWhen: (before, after) =>
          before.saved != after.saved && after.saved != null,
      listener: (context, state) => widget.onSaved(state.saved!),
      builder: (context, state) {
        String? error(AdminField field) {
          final code = state.errors[field];
          return code == null ? null : l10n.message(code);
        }

        return PlatformFormPage(
          title: l10n.platformAdminFormTitle,
          submitLabel: l10n.platformAdminFormCreate,
          changes: _changes,
          isDirty: _dirty,
          busy: state.busy,
          saved: state.saved != null,
          failure: state.failure,
          onSubmit: _submit,
          children: [
            Row(
              children: [
                Icon(
                  Icons.badge_outlined,
                  color: context.colors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.platformAdminFormCargo,
                    key: const Key('admin_cargo'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            PlatformTextField(
              key: const Key('field_identification'),
              controller: _identification,
              label: l10n.platformAdminFormIdentification,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(AdminField.identification),
              keyboardType: TextInputType.number,
              onChanged: (_) => viewModel.edited(AdminField.identification),
            ),
            PlatformTextField(
              key: const Key('field_names'),
              controller: _names,
              label: l10n.platformAdminFormNames,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(AdminField.names),
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              onChanged: (_) => viewModel.edited(AdminField.names),
            ),
            PlatformTextField(
              key: const Key('field_surnames'),
              controller: _surnames,
              label: l10n.platformAdminFormSurnames,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(AdminField.surnames),
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.familyName],
              onChanged: (_) => viewModel.edited(AdminField.surnames),
            ),
            PlatformTextField(
              key: const Key('field_email'),
              controller: _email,
              label: l10n.platformAdminFormEmail,
              isRequired: true,
              enabled: !state.busy,
              errorText: error(AdminField.email),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => viewModel.edited(AdminField.email),
            ),
            PlatformTextField(
              key: const Key('field_phone'),
              controller: _phone,
              label: l10n.platformAdminFormPhone,
              enabled: !state.busy,
              errorText: error(AdminField.phone),
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              onChanged: (_) => viewModel.edited(AdminField.phone),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PasswordField(
                  key: const Key('field_password'),
                  controller: _password,
                  label: l10n.platformAdminFormPassword,
                  isRequired: true,
                  enabled: !state.busy,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) => viewModel.edited(AdminField.password),
                ),
                if (error(AdminField.password) case final text?)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(
                      text,
                      key: const Key('password_error'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.danger,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                PasswordRequirements(password: _password),
              ],
            ),
          ],
        );
      },
    );
  }
}
