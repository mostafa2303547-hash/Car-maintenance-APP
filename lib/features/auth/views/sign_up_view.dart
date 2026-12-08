import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/sign_up_controller.dart';
import '../validators.dart';
import '../widgets/auth_messages.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/password_strength_meter.dart';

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
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _password.addListener(_passwordChanged);
    _email.addListener(_passwordChanged);
  }

  String _lastPassword = '';
  String _lastEmail = '';

  /// Feeds the strength meter; only real text changes count, not cursor
  /// moves.
  void _passwordChanged() {
    if (_password.text == _lastPassword && _email.text == _lastEmail) return;
    _lastPassword = _password.text;
    _lastEmail = _email.text;
    context.read<SignUpController>().passwordChanged(
      _password.text,
      email: _email.text,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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
      top: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppBackButton(),
      ),
      form: [
        const SizedBox(height: AppSpace.s3),
        AppScreenTitle(title: l10n.signUpTitle, subtitle: l10n.signUpSubtitle),
        const SizedBox(height: AppSpace.s6),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: l10n.fieldName,
                errorText: l10n.fieldError(controller.nameError),
                autocorrect: false,
                autofillHints: const [AutofillHints.name],
                nextFocus: _emailFocus,
                onFocusLost: () => controller.checkName(_name.text),
              ),
              const SizedBox(height: AppSpace.s4),
              AppTextField(
                controller: _email,
                focusNode: _emailFocus,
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
                helperText: l10n.passwordHelper(
                  kMinPasswordLength,
                  kMaxPasswordLength,
                ),
                errorText: l10n.fieldError(controller.passwordError),
                obscurable: true,
                autofillHints: const [AutofillHints.newPassword],
                nextFocus: _confirmFocus,
                onFocusLost: () => controller.checkPassword(
                  _password.text,
                  _confirm.text,
                  email: _email.text,
                ),
              ),
              if (controller.strength case final strength?)
                PasswordStrengthMeter(
                  result: strength,
                  flagMissing: controller.flagMissingKinds,
                ),
              const SizedBox(height: AppSpace.s4),
              AppTextField(
                controller: _confirm,
                focusNode: _confirmFocus,
                label: l10n.fieldConfirmPassword,
                errorText: l10n.fieldError(controller.confirmError),
                obscurable: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onFocusLost: () =>
                    controller.checkConfirm(_password.text, _confirm.text),
              ),
            ],
          ),
        ),
      ],
      bottom: [
        if (error != null) ...[
          AppErrorBanner(message: l10n.authFailure(error)),
          const SizedBox(height: AppSpace.s4),
        ],
        AppPrimaryButton(
          label: l10n.signUpButton,
          isLoading: controller.isLoading,
          onPressed: _submit,
        ),
        // TODO(2.2b): "or" divider and "Continue with Google" go here.
        const SizedBox(height: AppSpace.s2),
        AuthSwitchLink(
          prompt: l10n.haveAccountPrompt,
          action: l10n.loginLink,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
