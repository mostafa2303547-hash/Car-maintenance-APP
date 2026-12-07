import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/sign_up_controller.dart';
import '../widgets/auth_messages.dart';
import '../widgets/auth_widgets.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SignUpController(
        context.read<AuthService>(),
        context.read<Repositories>().user,
      ),
      child: const _SignUpForm(),
    );
  }
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final created = await context.read<SignUpController>().submit(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      confirm: _confirm.text,
      languageCode: context.read<LanguageController>().languageCode,
    );
    if (!created || !mounted) return;
    // A new account has no car, so the splash sends it to "Add your
    // first car".
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.splash, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<SignUpController>();
    final error = controller.error;

    return AuthScaffold(
      showBack: true,
      children: [
        AuthHeader(title: l10n.signUpTitle, subtitle: l10n.signUpSubtitle),
        AutofillGroup(
          child: Column(
            children: [
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  labelText: l10n.fieldName,
                  errorText: l10n.fieldError(controller.nameError),
                  prefixIcon: const Icon(Icons.person_rounded),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: l10n.fieldEmail,
                  errorText: l10n.fieldError(controller.emailError),
                  prefixIcon: const Icon(Icons.email_rounded),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              PasswordField(
                controller: _password,
                label: l10n.fieldPassword,
                errorText: l10n.fieldError(controller.passwordError),
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: AppSpace.s4),
              PasswordField(
                controller: _confirm,
                label: l10n.fieldConfirmPassword,
                errorText: l10n.fieldError(controller.confirmError),
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s6),
        if (error != null) AuthErrorBanner(message: l10n.authFailure(error)),
        AuthSubmitButton(
          label: l10n.signUpButton,
          isLoading: controller.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpace.s4),
        AuthSwitchLink(
          prompt: l10n.haveAccountPrompt,
          action: l10n.loginLink,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
