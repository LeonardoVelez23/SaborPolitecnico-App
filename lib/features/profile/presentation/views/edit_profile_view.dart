import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Editar nombres, apellidos y teléfono (RF-06).
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.profileEditData)),
    body: BlocBuilder<ProfileViewModel, ProfileState>(
      // Una vez con perfil, el formulario no se reconstruye (guardaría lo
      // escrito). Sin perfil, sí: para pasar de cargando a error y volver.
      buildWhen: (a, b) =>
          a.profile == null &&
          (b.profile != null || a.status != b.status || a.error != b.error),
      builder: (context, state) => switch (state) {
        ProfileState(profile: final profile?) => _EditForm(profile: profile),
        ProfileState(status: ProfileStatus.failure, :final error?) =>
          MessageView.error(
            key: const Key('edit_profile_error'),
            failure: error,
            onRetry: context.read<ProfileViewModel>().load,
          ),
        _ => const LoadingView(),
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
      ),
    );
    if (!ok || !mounted) return;
    messenger.showAppSnackBar(content: Text(saved));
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
  // Campo fijo: fondo crema más oscuro, sin borde y con candado. No usa
  // `enabled: false` porque Material lo pinta al 38 % (2,2:1 sobre crema).
  Widget build(BuildContext context) {
    final colors = context.colors;
    final noBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide.none,
    );
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colors.textSecondary),
        floatingLabelStyle: TextStyle(color: colors.textSecondary),
        prefixIcon: Icon(icon, color: colors.textSecondary),
        suffixIcon: Icon(Icons.lock_outline, color: colors.textMuted, size: 18),
        filled: true,
        fillColor: colors.bgTertiary,
        border: noBorder,
        enabledBorder: noBorder,
      ),
      child: Text(value, style: TextStyle(color: colors.textPrimary)),
    );
  }
}
