import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/delete_account_controller.dart';

/// More, Delete account: what is deleted, the phrase to type, the password,
/// and a red button.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DeleteAccountController(
        context.read<AuthService>(),
        context.read<Repositories>().user(context.signedInUid),
      ),
      child: const _DeleteAccountForm(),
    );
  }
}

class _DeleteAccountForm extends StatefulWidget {
  const _DeleteAccountForm();

  @override
  State<_DeleteAccountForm> createState() => _DeleteAccountFormState();
}

class _DeleteAccountFormState extends State<_DeleteAccountForm> {
  final _phrase = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _phrase.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    final deleted = await context.read<DeleteAccountController>().submit(
      phrase: _phrase.text,
      password: _password.text,
    );
    if (!deleted || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    showAppToast(context, l10n.deleteAccountDone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<DeleteAccountController>();
    String? fieldError(String? key) => switch (key) {
      null => null,
      errorDeletePhrase => l10n.errorDeletePhrase,
      _ => l10n.errorFieldRequired,
    };
    final failure = switch (controller.failure) {
      null => null,
      DeleteAccountFailure.wrongPassword => l10n.deleteAccountWrongPassword,
      DeleteAccountFailure.offline => l10n.deleteAccountOffline,
      DeleteAccountFailure.login => l10n.deleteAccountLoginFailed,
      DeleteAccountFailure.tooManyRequests => l10n.authErrorTooManyRequests,
    };
    final text = Theme.of(context).textTheme;

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: AppFormBar(title: l10n.deleteAccountTitle),
      form: [
        const SizedBox(height: AppSpace.s4),
        Text(l10n.deleteAccountWarning, style: text.bodyLarge),
        const SizedBox(height: AppSpace.s2),
        Text(
          l10n.deleteAccountWhat,
          style: text.bodyMedium?.copyWith(color: context.colors.inkMuted),
        ),
        const SizedBox(height: AppSpace.s6),
        AppTextField(
          controller: _phrase,
          label: l10n.deleteAccountPhraseLabel,
          helperText: l10n.deleteAccountPhraseHelper(
            l10n.localeName == 'ar' ? kDeletePhraseAr : kDeletePhraseEn,
          ),
          errorText: fieldError(controller.phraseError),
          autocorrect: false,
          nextFocus: _passwordFocus,
        ),
        const SizedBox(height: AppSpace.s4),
        AppTextField(
          controller: _password,
          focusNode: _passwordFocus,
          label: l10n.fieldPassword,
          errorText: fieldError(controller.passwordError),
          obscurable: true,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _delete(),
        ),
      ],
      bottom: [
        if (failure != null) ...[
          AppErrorBanner(message: failure),
          const SizedBox(height: AppSpace.s4),
        ],
        AppPrimaryButton(
          label: l10n.deleteAccountButton,
          destructive: true,
          isLoading: controller.isLoading,
          onPressed: _delete,
        ),
      ],
    );
  }
}
