import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/domain/tipo_cliente.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Editar nombres, apellidos, teléfono y tipo de cliente (RF-06).
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.profileEditData)),
    body: BlocBuilder<ProfileViewModel, ProfileState>(
      buildWhen: (a, b) => a.profile == null && b.profile != null,
      builder: (context, state) => switch (state.profile) {
        final profile? => _EditForm(profile: profile),
        null => const LoadingView(),
      },
    ),
  );
}

class _EditForm extends StatefulWidget {
  const _EditForm({required this.profile});

  final UserProfile profile;

  @override
  State<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends State<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nombres = TextEditingController(text: widget.profile.nombres);
  late final _apellidos = TextEditingController(text: widget.profile.apellidos);
  late final _telefono = TextEditingController(
    text: widget.profile.telefono ?? '',
  );
  late TipoCliente? _tipo = widget.profile.tipoCliente;

  @override
  void initState() {
    super.initState();
    // Un error de una edición anterior no se muestra al volver.
    context.read<ProfileViewModel>().clearAction();
  }

  @override
  void dispose() {
    _nombres.dispose();
    _apellidos.dispose();
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.profileSaved;
    final ok = await context.read<ProfileViewModel>().save(
      ProfileChanges(
        nombres: _nombres.text,
        apellidos: _apellidos.text,
        telefono: _telefono.text,
        tipoCliente: _tipo,
      ),
    );
    if (!ok || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(saved)));
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileViewModel, ProfileState>(
        builder: (context, state) {
          final enabled = !state.isSaving;
          final l10n = context.l10n;
          return Form(
            key: _formKey,
            child: ListView(
              padding: context.centered(
                const EdgeInsets.fromLTRB(16, 16, 16, 32),
                maxWidth: ContentWidth.form,
              ),
              children: [
                if (state.actionError case final failure?) ...[
                  ErrorBanner(message: l10n.failure(failure)),
                  const SizedBox(height: 16),
                ],
                _ReadOnly(
                  label: l10n.registerIdentification,
                  value: widget.profile.identificacion,
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 12),
                _ReadOnly(
                  label: l10n.email,
                  value: widget.profile.correo,
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.profileFixedFields,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('edit_nombres'),
                  controller: _nombres,
                  enabled: enabled,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.registerNames,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) => l10n.validation(
                    Validators.required(v, MessageCode.enterNames),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('edit_apellidos'),
                  controller: _apellidos,
                  enabled: enabled,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.registerSurnames,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) => l10n.validation(
                    Validators.required(v, MessageCode.enterSurnames),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('edit_telefono'),
                  controller: _telefono,
                  enabled: enabled,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.registerPhone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  validator: (v) =>
                      l10n.validation(Validators.optionalPhone(v)),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TipoCliente>(
                  key: const Key('edit_tipo'),
                  initialValue: _tipo,
                  onChanged: enabled ? (v) => setState(() => _tipo = v) : null,
                  validator: (v) => v == null ? l10n.msgChooseClientType : null,
                  decoration: InputDecoration(
                    labelText: l10n.registerClientType,
                    prefixIcon: const Icon(Icons.school_outlined),
                  ),
                  items: [
                    for (final tipo in TipoCliente.values)
                      DropdownMenuItem(
                        value: tipo,
                        child: Text(l10n.clientType(tipo)),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                BusyButton(
                  key: const Key('edit_save'),
                  label: l10n.profileSave,
                  busy: state.isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          );
        },
      );
}

class _ReadOnly extends StatelessWidget {
  const _ReadOnly({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      enabled: false,
    ),
    child: Text(value),
  );
}
