import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/verify_email_controller.dart';
import '../widgets/auth_messages.dart';
import '../widgets/auth_widgets.dart';

/// Shown after sign up, and on every start until the email is verified.
class VerifyEmailView extends StatelessWidget {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VerifyEmailController(context.read<AuthService>()),
      child: const _VerifyEmailBody(),
    );
  }
}

class _VerifyEmailBody extends StatelessWidget {
  const _VerifyEmailBody();

  Future<void> _check(BuildContext context) async {
    final verified = await context
        .read<VerifyEmailController>()
        .checkVerified();
    if (!verified || !context.mounted) return;
    // The splash picks "Add your first car" or Home.
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.splash, (_) => false);
  }

  Future<void> _logout(BuildContext context) async {
    final done = await context.read<VerifyEmailController>().logout();
    if (!done || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<VerifyEmailController>();
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.colors.inkMuted);
    final message = switch (controller.message) {
      null => null,
      VerifyEmailMessage.notVerifiedYet => l10n.verifyEmailNotYet,
      VerifyEmailMessage.sent => l10n.verifyEmailSent,
      VerifyEmailMessage.failed => l10n.authFailure(
        controller.error ?? AuthFailureCode.unknown,
      ),
    };

    return AuthScaffold(
      top: const SizedBox.shrink(),
      form: [
        const SizedBox(height: AppSpace.s6),
        Icon(
          Icons.mark_email_unread_rounded,
          size: AppSize.iconTile,
          color: context.colors.brandText,
        ),
        const SizedBox(height: AppSpace.s4),
        AppScreenTitle(
          title: l10n.verifyEmailTitle,
          subtitle: l10n.verifyEmailMessage(controller.email),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(l10n.verifyEmailSpamHint, style: muted),
        if (message != null) ...[
          const SizedBox(height: AppSpace.s4),
          controller.message == VerifyEmailMessage.sent
              ? Text(message, style: muted)
              : AppErrorBanner(message: message),
        ],
      ],
      bottom: [
        AppPrimaryButton(
          label: l10n.verifyEmailDone,
          isLoading: controller.isBusy,
          onPressed: () => _check(context),
        ),
        const SizedBox(height: AppSpace.s2),
        Center(
          child: AppTextButton(
            label: controller.secondsLeft > 0
                ? l10n.resendEmailIn(formatCountdown(controller.secondsLeft))
                : l10n.resendEmail,
            onPressed: controller.canResend ? controller.resend : null,
          ),
        ),
        Center(
          child: AppTextButton(
            label: l10n.logoutTitle,
            onPressed: () => _logout(context),
          ),
        ),
      ],
    );
  }
}
