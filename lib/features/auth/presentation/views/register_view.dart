import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';

/// Crear cuenta de cliente (RF-01).
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _identificacion = TextEditingController();
  final _nombres = TextEditingController();
  final _apellidos = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _contrasenia = TextEditingController();
  final _confirmacion = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _identificacion,
      _nombres,
      _apellidos,
      _correo,
      _telefono,
      _contrasenia,
      _confirmacion,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<RegisterViewModel>().submit(
      identificacion: _identificacion.text,
      nombres: _nombres.text,
      apellidos: _apellidos.text,
      correo: _correo.text,
      telefono: _telefono.text,
      contrasenia: _contrasenia.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: BlocBuilder<RegisterViewModel, RegisterState>(
          builder: (context, state) {
            final viewModel = context.read<RegisterViewModel>();
            final enabled = !state.isSubmitting;
            return Form(
              key: _formKey,
              child: AutofillGroup(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  children: [
                    Text(
                      'Regístrate para pedir desde la app.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (state.errorMessage case final message?) ...[
                      ErrorBanner(message: message),
                      const SizedBox(height: 16),
                    ],
                    _field(
                      key: 'register_identificacion',
                      controller: _identificacion,
                      label: 'Identificación (cédula o pasaporte)',
                      icon: Icons.badge_outlined,
                      enabled: enabled,
                      keyboardType: TextInputType.text,
                      validator: (v) =>
                          Validators.required(v, 'tu identificación'),
                    ),
                    _field(
                      key: 'register_nombres',
                      controller: _nombres,
                      label: 'Nombres',
                      icon: Icons.person_outline,
                      enabled: enabled,
                      autofill: const [AutofillHints.givenName],
                      capitalization: TextCapitalization.words,
                      validator: (v) => Validators.required(v, 'tus nombres'),
                    ),
                    _field(
                      key: 'register_apellidos',
                      controller: _apellidos,
                      label: 'Apellidos',
                      icon: Icons.person_outline,
                      enabled: enabled,
                      autofill: const [AutofillHints.familyName],
                      capitalization: TextCapitalization.words,
                      validator: (v) => Validators.required(v, 'tus apellidos'),
                    ),
                    _field(
                      key: 'register_correo',
                      controller: _correo,
                      label: 'Correo electrónico',
                      icon: Icons.mail_outline,
                      enabled: enabled,
                      keyboardType: TextInputType.emailAddress,
                      autofill: const [AutofillHints.email],
                      validator: Validators.email,
                    ),
                    _field(
                      key: 'register_telefono',
                      controller: _telefono,
                      label: 'Teléfono (opcional)',
                      icon: Icons.phone_outlined,
                      enabled: enabled,
                      keyboardType: TextInputType.phone,
                      autofill: const [AutofillHints.telephoneNumber],
                      validator: Validators.optionalPhone,
                    ),
                    DropdownButtonFormField<TipoCliente>(
                      key: const Key('register_tipo'),
                      initialValue: state.tipoCliente,
                      onChanged: enabled ? viewModel.selectTipoCliente : null,
                      validator: (v) =>
                          v == null ? 'Elige el tipo de cliente.' : null,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de cliente',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      items: [
                        for (final tipo in TipoCliente.values)
                          DropdownMenuItem(
                            value: tipo,
                            child: Text(tipo.label),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_password'),
                      controller: _contrasenia,
                      label: 'Contraseña',
                      enabled: enabled,
                      helperText: Validators.passwordPolicy,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_confirm'),
                      controller: _confirmacion,
                      label: 'Confirmar contraseña',
                      enabled: enabled,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          Validators.confirmPassword(v, _contrasenia.text),
                    ),
                    const SizedBox(height: 16),
                    _LegalConsent(state: state, enabled: enabled),
                    const SizedBox(height: 24),
                    BusyButton(
                      key: const Key('register_submit'),
                      label: 'Crear cuenta',
                      busy: state.isSubmitting,
                      onPressed:
                          state.acceptedTerms &&
                              state.legalStatus == LegalVersionStatus.ready
                          ? _submit
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('¿Ya tienes cuenta?', style: textTheme.bodyMedium),
                        TextButton(
                          onPressed: enabled ? () => context.pop() : null,
                          child: const Text('Inicia sesión'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _field({
    required String key,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    required FormFieldValidator<String> validator,
    TextInputType keyboardType = TextInputType.text,
    Iterable<String>? autofill,
    TextCapitalization capitalization = TextCapitalization.none,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: Key(key),
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      autofillHints: autofill,
      validator: validator,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    ),
  );
}

/// Aceptación de los términos y la política de datos (LOPDP).
class _LegalConsent extends StatelessWidget {
  const _LegalConsent({required this.state, required this.enabled});

  final RegisterState state;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<RegisterViewModel>();
    final textTheme = Theme.of(context).textTheme;

    if (state.legalStatus == LegalVersionStatus.failure) {
      return Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: context.colors.warning),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('No se pudieron cargar los términos y condiciones.'),
          ),
          TextButton(
            onPressed: viewModel.loadLegalVersion,
            child: const Text('Reintentar'),
          ),
        ],
      );
    }

    final ready = state.legalStatus == LegalVersionStatus.ready;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          key: const Key('register_accept'),
          value: state.acceptedTerms,
          onChanged: enabled && ready
              ? (v) => viewModel.setAcceptedTerms(accepted: v ?? false)
              : null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Leí y acepto los términos y condiciones y la política de '
            'protección de datos personales.',
            style: textTheme.bodyMedium,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('terminos')),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Ver términos'),
            ),
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('privacidad')),
              icon: const Icon(Icons.privacy_tip_outlined, size: 18),
              label: const Text('Ver política de datos'),
            ),
          ],
        ),
      ],
    );
  }
}
