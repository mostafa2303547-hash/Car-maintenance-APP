import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final sent = await context.read<ForgotPasswordController>().submit(
      _email.text,
    );
    if (!sent || !mounted) return;
    // The same message whether or not the account exists.
    showAppToast(context, AppLocalizations.of(context)!.resetLinkSent);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ForgotPasswordController>();
    final error = controller.error;
    final secondsLeft = controller.resendSecondsLeft;

    return AuthScaffold(
      top: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppBackButton(),
      ),
      form: [
        const SizedBox(height: AppSpace.s3),
        AppScreenTitle(
          title: l10n.forgotPasswordTitle,
          subtitle: l10n.forgotPasswordMessage,
        ),
        const SizedBox(height: AppSpace.s6),
        AppTextField(
          controller: _email,
          label: l10n.fieldEmail,
          hintText: l10n.emailHint,
          errorText: l10n.fieldError(controller.emailError),
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          onFocusLost: () => controller.checkEmail(_email.text),
        ),
        const SizedBox(height: AppSpace.s6),
        if (error != null) ...[
          AppErrorBanner(message: l10n.authFailure(error)),
          const SizedBox(height: AppSpace.s4),
        ],
        if (!controller.linkSent)
          AppPrimaryButton(
            label: l10n.sendResetLinkButton,
            isLoading: controller.isLoading,
            onPressed: _submit,
          )
        else ...[
          Text(
            l10n.resetSpamHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.s1),
          Center(
            child: AppTextButton(
              label: secondsLeft > 0
                  ? l10n.resendLinkIn(formatCountdown(secondsLeft))
                  : l10n.resendLink,
              onPressed: controller.canSend ? _submit : null,
            ),
          ),
        ],
      ],
    );
  }
}
