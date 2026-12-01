import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/password_field.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// El correo de Google ya es de una cuenta con contraseña: se pide una sola
/// vez para vincularla (RF-51). Nunca se une una cuenta solo por el correo.
class LinkSocialAccountView extends StatefulWidget {
  const LinkSocialAccountView({required this.email, super.key});

  final String email;

  @override
  State<LinkSocialAccountView> createState() => _LinkSocialAccountViewState();
}

class _LinkSocialAccountViewState extends State<LinkSocialAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LinkSocialAccountViewModel>().submit(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<LinkSocialAccountViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.socialLinkTitle)),
      body: SafeArea(
        child: BlocBuilder<LinkSocialAccountViewModel, LinkSocialAccountState>(
          builder: (context, state) {
            final enabled = !state.isSubmitting;
            return Form(
              key: _formKey,
              child: ListView(
                padding: context.centered(
                  const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  maxWidth: ContentWidth.form,
                ),
                children: [
                  Text(context.l10n.socialLinkBody(widget.email)),
                  const SizedBox(height: 20),
                  if (state.error case final failure?) ...[
                    ErrorBanner(
                      key: const Key('link_error'),
                      message: context.l10n.failure(failure),
                    ),
                    const SizedBox(height: 16),
                  ],
                  PasswordField(
                    key: const Key('link_password'),
                    controller: _password,
                    label: context.l10n.password,
                    enabled: enabled,
                    isRequired: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onChanged: (_) => viewModel.clearError(),
                    onSubmitted: (_) => _submit(),
                    validator: (v) => context.l10n.validation(
                      (v ?? '').isEmpty ? MessageCode.enterLoginPassword : null,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('link_forgot'),
                      onPressed: enabled
                          ? () => context.push(AppRoutes.recoverPassword)
                          : null,
                      child: Text(context.l10n.loginForgot),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BusyButton(
                    key: const Key('link_submit'),
                    label: context.l10n.socialLinkSubmit,
                    busy: state.isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
