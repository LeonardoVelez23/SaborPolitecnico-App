import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/legal_consent.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Completar el registro tras entrar con Google por primera vez (RF-50):
/// identificación, teléfono opcional, nombres y apellidos precargados del
/// proveedor (editables) y aceptar los términos vigentes. El correo es el
/// del proveedor y no hay contraseña.
class CompleteSocialRegistrationView extends StatefulWidget {
  const CompleteSocialRegistrationView({required this.profile, super.key});

  final SocialProfile profile;

  @override
  State<CompleteSocialRegistrationView> createState() =>
      _CompleteSocialRegistrationViewState();
}

class _CompleteSocialRegistrationViewState
    extends State<CompleteSocialRegistrationView> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _identificacion = TextEditingController();
  late final _nombres = TextEditingController(text: widget.profile.nombres);
  late final _apellidos = TextEditingController(text: widget.profile.apellidos);
  final _telefono = TextEditingController();

  @override
  void dispose() {
    for (final c in [_identificacion, _nombres, _apellidos, _telefono]) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<CompleteSocialRegistrationViewModel>().submit(
      identificacion: _identificacion.text,
      nombres: _nombres.text,
      apellidos: _apellidos.text,
      telefono: _telefono.text,
    );
  }

  bool _canSubmit(CompleteSocialRegistrationState state) =>
      state.acceptedTerms && state.legalStatus == LegalVersionStatus.ready;

  String? _disabledReason(CompleteSocialRegistrationState state) {
    if (state.isSubmitting) return null;
    return switch (state.legalStatus) {
      LegalVersionStatus.loading => context.l10n.registerTermsLoading,
      LegalVersionStatus.failure => context.l10n.registerTermsLoadError,
      LegalVersionStatus.ready when !state.acceptedTerms =>
        context.l10n.registerAcceptTermsHint,
      LegalVersionStatus.ready => null,
    };
  }

  void _showError(BuildContext context, CompleteSocialRegistrationState state) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.failure(state.error!),
        Directionality.of(context),
      ),
    );
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final email = widget.profile.correo;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.socialCompleteTitle)),
      body: SafeArea(
        child:
            BlocConsumer<
              CompleteSocialRegistrationViewModel,
              CompleteSocialRegistrationState
            >(
              listenWhen: (a, b) => b.error != null && a.error != b.error,
              listener: _showError,
              builder: (context, state) {
                final viewModel = context
                    .read<CompleteSocialRegistrationViewModel>();
                final enabled = !state.isSubmitting;
                return Form(
                  key: _formKey,
                  child: ListView(
                    controller: _scroll,
                    padding: context.centered(
                      const EdgeInsets.fromLTRB(24, 16, 24, 32),
                      maxWidth: ContentWidth.form,
                    ),
                    children: [
                      Text(
                        email.isEmpty
                            ? context.l10n.socialCompleteNoEmail
                            : context.l10n.socialCompleteSubtitle(email),
                        style: textTheme.bodyMedium?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const RequiredFieldsLegend(),
                      const SizedBox(height: 12),
                      if (state.error case final failure?) ...[
                        ErrorBanner(message: context.l10n.failure(failure)),
                        const SizedBox(height: 16),
                      ],
                      _field(
                        key: 'social_identificacion',
                        controller: _identificacion,
                        label: context.l10n.registerIdentification,
                        icon: Icons.badge_outlined,
                        enabled: enabled,
                        isRequired: true,
                        validator: (v) => context.l10n.validation(
                          Validators.required(
                            v,
                            MessageCode.enterIdentification,
                          ),
                        ),
                      ),
                      _field(
                        key: 'social_nombres',
                        controller: _nombres,
                        label: context.l10n.registerNames,
                        icon: Icons.person_outline,
                        enabled: enabled,
                        isRequired: true,
                        capitalization: TextCapitalization.words,
                        validator: (v) => context.l10n.validation(
                          Validators.required(v, MessageCode.enterNames),
                        ),
                      ),
                      _field(
                        key: 'social_apellidos',
                        controller: _apellidos,
                        label: context.l10n.registerSurnames,
                        icon: Icons.person_outline,
                        enabled: enabled,
                        isRequired: true,
                        capitalization: TextCapitalization.words,
                        validator: (v) => context.l10n.validation(
                          Validators.required(v, MessageCode.enterSurnames),
                        ),
                      ),
                      _field(
                        key: 'social_telefono',
                        controller: _telefono,
                        label: context.l10n.registerPhone,
                        icon: Icons.phone_outlined,
                        enabled: enabled,
                        keyboardType: TextInputType.phone,
                        action: TextInputAction.done,
                        validator: (v) => context.l10n.validation(
                          Validators.optionalPhone(v),
                        ),
                      ),
                      LegalConsent(
                        legalStatus: state.legalStatus,
                        accepted: state.acceptedTerms,
                        enabled: enabled,
                        onChanged: (v) =>
                            viewModel.setAcceptedTerms(accepted: v),
                        onRetry: viewModel.loadLegalVersion,
                      ),
                      const SizedBox(height: 24),
                      BusyButton(
                        key: const Key('social_register_submit'),
                        label: context.l10n.createAccount,
                        busy: state.isSubmitting,
                        onPressed: _canSubmit(state) ? _submit : null,
                      ),
                      if (_disabledReason(state) case final reason?) ...[
                        const SizedBox(height: 8),
                        Text(
                          reason,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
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
    TextInputAction action = TextInputAction.next,
    TextCapitalization capitalization = TextCapitalization.none,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: Key(key),
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: action,
      autocorrect: false,
      validator: validator,
      decoration: InputDecoration(
        label: FieldLabel(label, isRequired: isRequired),
        prefixIcon: Icon(icon),
      ),
    ),
  );
}
