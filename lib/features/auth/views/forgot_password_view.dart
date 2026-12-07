import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/auth_form_status.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/auth_messages.dart';
import '../widgets/auth_widgets.dart';

/// Takes the email typed on the Login screen as its route argument.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          ForgotPasswordController(context.read<AuthService>()),
      child: const _ForgotPasswordForm(),
    );
  }
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _email = TextEditingController();
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final email = ModalRoute.of(context)?.settings.arguments;
    if (email is String) _email.text = email;
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordController>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ForgotPasswordController>();
    final error = controller.error;

    if (controller.status == AuthFormStatus.success) {
      // The same message whether or not the account exists.
      return AuthScaffold(
        showBack: true,
        children: [
          EmptyState(
            icon: Icons.mark_email_read_rounded,
            title: l10n.resetSentTitle,
            message: l10n.resetSentMessage(_email.text.trim()),
            actionLabel: l10n.backToLogin,
            onAction: () => Navigator.pop(context),
          ),
        ],
      );
    }

    return AuthScaffold(
      showBack: true,
      children: [
        AuthHeader(
          title: l10n.forgotPasswordTitle,
          subtitle: l10n.forgotPasswordMessage,
        ),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l10n.fieldEmail,
            errorText: l10n.fieldError(controller.emailError),
            prefixIcon: const Icon(Icons.email_rounded),
          ),
        ),
        const SizedBox(height: AppSpace.s6),
        if (error != null) AuthErrorBanner(message: l10n.authFailure(error)),
        AuthSubmitButton(
          label: l10n.sendResetLinkButton,
          isLoading: controller.isLoading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
