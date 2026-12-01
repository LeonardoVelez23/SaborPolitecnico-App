import 'dart:async';

import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/legal_consent.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/password_requirements.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Crear cuenta de cliente (RF-01).
class RegisterView extends StatefulWidget {
  const RegisterView({this.social, super.key});

  /// "Continuar con Google" arriba del formulario (RF-49); lo arma el
  /// router.
  final Widget? social;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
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
    _scroll.dispose();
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

  bool _canSubmit(RegisterState state) =>
      state.acceptedTerms && state.legalStatus == LegalVersionStatus.ready;

  /// Motivo por el que "Crear cuenta" está inactivo, o null si está activo.
  String? _disabledReason(BuildContext context, RegisterState state) {
    if (state.isSubmitting) return null;
    return switch (state.legalStatus) {
      LegalVersionStatus.loading => context.l10n.registerTermsLoading,
      LegalVersionStatus.failure => context.l10n.registerTermsLoadError,
      LegalVersionStatus.ready when !state.acceptedTerms =>
        context.l10n.registerAcceptTermsHint,
      LegalVersionStatus.ready => null,
    };
  }

  void _showError(BuildContext context, RegisterState state) {
    final message = context.l10n.failure(state.error!);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ),
    );
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      unawaited(
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.createAccount)),
      body: SafeArea(
        // El error va arriba del formulario y se envía desde abajo: al fallar
        // se sube hasta él y se anuncia al lector de pantalla (UX-07).
        child: BlocConsumer<RegisterViewModel, RegisterState>(
          listenWhen: (a, b) => b.error != null && a.error != b.error,
          listener: _showError,
          builder: (context, state) {
            final enabled = !state.isSubmitting;
            return Form(
              key: _formKey,
              child: AutofillGroup(
                child: ListView(
                  controller: _scroll,
                  padding: context.centered(
                    const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    maxWidth: ContentWidth.form,
                  ),
                  children: [
                    Text(
                      context.l10n.registerSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.social case final social?) ...[
                      social,
                      const SizedBox(height: 20),
                    ],
                    const RequiredFieldsLegend(),
                    const SizedBox(height: 12),
                    if (state.error case final failure?) ...[
                      ErrorBanner(message: context.l10n.failure(failure)),
                      const SizedBox(height: 16),
                    ],
                    _field(
                      key: 'register_identificacion',
                      isRequired: true,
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
                      isRequired: true,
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
                      isRequired: true,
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
                      isRequired: true,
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
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_password'),
                      controller: _contrasenia,
                      label: context.l10n.password,
                      enabled: enabled,
                      isRequired: true,
                      validator: (v) =>
                          context.l10n.validation(newPasswordError(v)),
                    ),
                    const SizedBox(height: 8),
                    PasswordRequirements(
                      password: _contrasenia,
                      confirmation: _confirmacion,
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      key: const Key('register_confirm'),
                      controller: _confirmacion,
                      label: context.l10n.confirmPassword,
                      enabled: enabled,
                      isRequired: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (_canSubmit(state)) _submit();
                      },
                      validator: (v) => context.l10n.validation(
                        Validators.confirmPassword(v, _contrasenia.text),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LegalConsent(
                      legalStatus: state.legalStatus,
                      accepted: state.acceptedTerms,
                      enabled: enabled,
                      onChanged: (v) => context
                          .read<RegisterViewModel>()
                          .setAcceptedTerms(accepted: v),
                      onRetry: context
                          .read<RegisterViewModel>()
                          .loadLegalVersion,
                    ),
                    const SizedBox(height: 24),
                    BusyButton(
                      key: const Key('register_submit'),
                      label: context.l10n.createAccount,
                      busy: state.isSubmitting,
                      onPressed: _canSubmit(state) ? _submit : null,
                    ),
                    // Explica por qué el botón está inactivo (UX-12).
                    if (_disabledReason(context, state) case final reason?) ...[
                      const SizedBox(height: 8),
                      Text(
                        reason,
                        key: const Key('register_submit_hint'),
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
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
    bool isRequired = false,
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
      decoration: InputDecoration(
        label: FieldLabel(label, isRequired: isRequired),
        prefixIcon: Icon(icon),
      ),
    ),
  );
}
