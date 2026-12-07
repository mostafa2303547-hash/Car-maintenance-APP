import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/brand_wordmark.dart';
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
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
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
    final ios = context.isCupertino;

    return AuthScaffold(
      // Wraps to two lines at large text sizes.
      top: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpace.s3,
        runSpacing: AppSpace.s3,
        children: [
          const BrandWordmark(),
          AppPillButton(
            icon: Icons.language_rounded,
            label: l10n.otherLanguageName,
            onPressed: () => context.read<LanguageController>().toggle(),
          ),
        ],
      ),
      form: [
        SizedBox(height: ios ? AppSpace.s6 : AppSpace.s4),
        AppScreenTitle(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        const SizedBox(height: AppSpace.s6),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _email,
                label: l10n.fieldEmail,
                hintText: l10n.emailHint,
                errorText: l10n.fieldError(controller.emailError),
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                nextFocus: _passwordFocus,
                onFocusLost: () => controller.checkEmail(_email.text),
              ),
              const SizedBox(height: AppSpace.s4),
              AppTextField(
                controller: _password,
                focusNode: _passwordFocus,
                label: l10n.fieldPassword,
                errorText: l10n.fieldError(controller.passwordError),
                obscurable: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onFocusLost: () => controller.checkPassword(_password.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Align(
          alignment: ios
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: AppTextButton(
            inline: true,
            label: l10n.forgotPasswordLink,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.forgotPassword,
              arguments: _email.text.trim(),
            ),
          ),
        ),
      ],
      bottom: [
        if (error != null) ...[
          AppErrorBanner(message: l10n.authFailure(error)),
          const SizedBox(height: AppSpace.s4),
        ],
        AppPrimaryButton(
          label: l10n.loginButton,
          isLoading: controller.isLoading,
          onPressed: _submit,
        ),
        // TODO(2.2b): "or" divider and "Continue with Google" go here.
        const SizedBox(height: AppSpace.s2),
        if (ios)
          AuthSwitchLink(
            prompt: l10n.noAccountPrompt,
            action: l10n.createAccountLink,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.signUp),
          )
        else
          AppTextButton(
            label: l10n.createAccountLink,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.signUp),
          ),
      ],
    );
  }
}
