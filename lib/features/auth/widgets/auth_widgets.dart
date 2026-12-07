import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';

/// The frame every auth screen shares: [top] (logo and language, or the
/// back button), the form, then [bottom] pushed to the foot of the screen
/// (the main button and the switch link). Scrolls when the keyboard is up.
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

  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpace.s6,
                    ios ? AppSpace.s4 : AppSpace.s3,
                    AppSpace.s6,
                    AppSpace.s6,
                  ),
                  sliver: SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        top,
                        ...form,
                        const Spacer(),
                        const SizedBox(height: AppSpace.s6),
                        ...bottom,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
