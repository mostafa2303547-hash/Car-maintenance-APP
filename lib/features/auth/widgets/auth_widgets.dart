import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/adaptive/adaptive.dart';

/// The frame every auth screen shares: [top] (logo and language, or the
/// back button), the form, then [bottom] pushed to the foot of the screen
/// (the main button and the switch link).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.top,
    required this.form,
    this.bottom = const [],
  });

  final Widget top;
  final List<Widget> form;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(top: top, form: form, bottom: bottom);
  }
}

/// "New to 3addad? Create account": a muted prompt and a link, centred.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final style =
        (ios ? AppText.iosLink : Theme.of(context).textTheme.bodyMedium)
            ?.copyWith(
              color: context.colors.inkMuted,
              fontWeight: FontWeight.w400,
            );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: style),
        AppTextButton(label: action, onPressed: onPressed),
      ],
    );
  }
}
