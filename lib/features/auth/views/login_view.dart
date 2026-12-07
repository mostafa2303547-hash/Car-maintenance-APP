import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_messages.dart';
import '../widgets/auth_widgets.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LoginController(context.read<AuthService>()),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final signedIn = await context.read<LoginController>().submit(
      email: _email.text,
      password: _password.text,
    );
    if (!signedIn || !mounted) return;
    // The splash decides between Home and "Add your first car".
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.splash, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<LoginController>();
    final error = controller.error;

    return AuthScaffold(
      children: [
        AuthHeader(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        AutofillGroup(
          child: Column(
            children: [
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
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.forgotPassword,
              arguments: _email.text.trim(),
            ),
            child: Text(l10n.forgotPasswordLink),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        if (error != null) AuthErrorBanner(message: l10n.authFailure(error)),
        AuthSubmitButton(
          label: l10n.loginButton,
          isLoading: controller.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpace.s4),
        AuthSwitchLink(
          prompt: l10n.noAccountPrompt,
          action: l10n.createAccountLink,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.signUp),
        ),
      ],
    );
  }
}
