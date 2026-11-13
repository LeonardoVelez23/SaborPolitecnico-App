import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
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
      appBar: AppBar(title: Text(context.l10n.createAccount)),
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
                      context.l10n.registerSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (state.error case final failure?) ...[
                      ErrorBanner(message: context.l10n.failure(failure)),
                      const SizedBox(height: 16),
                    ],
                    _field(
                      key: 'register_identificacion',
                      controller: _identificacion,
                      label: context.l10n.registerIdentification,
                      icon: Icons.badge_outlined,
                      enabled: enabled,
                      keyboardType: TextInputType.text,
                      validator: (v) => context.l10n.validation(
                        Validators.required(v, MessageCode.enterIdentification),
                      ),
                    ),
                    _field(
                      key: 'register_nombres',
                      controller: _nombres,
                      label: context.l10n.registerNames,
                      icon: Icons.person_outline,
                      enabled: enabled,
                      autofill: const [AutofillHints.givenName],
                      capitalization: TextCapitalization.words,
                      validator: (v) => context.l10n.validation(
                        Validators.required(v, MessageCode.enterNames),
                      ),
                    ),
                    _field(
                      key: 'register_apellidos',
                      controller: _apellidos,
                      label: context.l10n.registerSurnames,
                      icon: Icons.person_outline,
                      enabled: enabled,
                      autofill: const [AutofillHints.familyName],
                      capitalization: TextCapitalization.words,
                      validator: (v) => context.l10n.validation(
                        Validators.required(v, MessageCode.enterSurnames),
                      ),
                    ),
                    _field(
                      key: 'register_correo',
                      controller: _correo,
                      label: context.l10n.email,
                      icon: Icons.mail_outline,
                      enabled: enabled,
                      keyboardType: TextInputType.emailAddress,
                      autofill: const [AutofillHints.email],
                      validator: (v) =>
                          context.l10n.validation(Validators.email(v)),
                    ),
                    _field(
                      key: 'register_telefono',
                      controller: _telefono,
                      label: context.l10n.registerPhone,
                      icon: Icons.phone_outlined,
                      enabled: enabled,
                      keyboardType: TextInputType.phone,
                      autofill: const [AutofillHints.telephoneNumber],
                      validator: (v) =>
                          context.l10n.validation(Validators.optionalPhone(v)),
                    ),
                    DropdownButtonFormField<TipoCliente>(
                      key: const Key('register_tipo'),
                      initialValue: state.tipoCliente,
                      onChanged: enabled ? viewModel.selectTipoCliente : null,
                      validator: (v) =>
                          v == null ? context.l10n.msgChooseClientType : null,
                      decoration: InputDecoration(
                        labelText: context.l10n.registerClientType,
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      items: [
                        for (final tipo in TipoCliente.values)
                          DropdownMenuItem(
                            value: tipo,
                            child: Text(_tipoLabel(context, tipo)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_password'),
                      controller: _contrasenia,
                      label: context.l10n.password,
                      enabled: enabled,
                      helperText: context.l10n.msgPasswordPolicy,
                      validator: (v) =>
                          context.l10n.validation(Validators.password(v)),
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_confirm'),
                      controller: _confirmacion,
                      label: context.l10n.confirmPassword,
                      enabled: enabled,
                      textInputAction: TextInputAction.done,
                      validator: (v) => context.l10n.validation(
                        Validators.confirmPassword(v, _contrasenia.text),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _LegalConsent(state: state, enabled: enabled),
                    const SizedBox(height: 24),
                    BusyButton(
                      key: const Key('register_submit'),
                      label: context.l10n.createAccount,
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
                        Text(
                          context.l10n.registerHaveAccount,
                          style: textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: enabled ? () => context.pop() : null,
                          child: Text(context.l10n.registerSignIn),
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
          Expanded(child: Text(context.l10n.registerTermsLoadError)),
          TextButton(
            onPressed: viewModel.loadLegalVersion,
            child: Text(context.l10n.retry),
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
          title: Text(context.l10n.registerAccept, style: textTheme.bodyMedium),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('terminos')),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: Text(context.l10n.registerViewTerms),
            ),
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('privacidad')),
              icon: const Icon(Icons.privacy_tip_outlined, size: 18),
              label: Text(context.l10n.registerViewPrivacy),
            ),
          ],
        ),
      ],
    );
  }
}

/// Nombre del tipo de cliente en el idioma de la app (`TipoCliente.label` es
/// el valor que espera la API, en español).
String _tipoLabel(BuildContext context, TipoCliente tipo) => switch (tipo) {
  TipoCliente.estudiante => context.l10n.clientTypeStudent,
  TipoCliente.docente => context.l10n.clientTypeTeacher,
  TipoCliente.administrativo => context.l10n.clientTypeStaff,
  TipoCliente.externo => context.l10n.clientTypeExternal,
};
