import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import 'platform.dart';

/// A one-column form screen: [top] (a bar or the back button), the [form],
/// then [bottom] pushed to the foot of the screen (the main button). It
/// stays still when everything fits (no scroll, bounce or stretch on either
/// platform) and only scrolls when it does not fit, for example with the
/// keyboard up or large text; at most 480 wide on tablets.
class AppFormScaffold extends StatelessWidget {
  const AppFormScaffold({
    super.key,
    required this.top,
    required this.form,
    this.bottom = const [],
    this.horizontalPadding = AppSpace.s6,
  });

  final Widget top;
  final List<Widget> form;
  final List<Widget> bottom;
  final double horizontalPadding;

  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(overscroll: false),
              child: CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: [
                  // The padding sits inside the fill, so a form that fits
                  // has nothing to scroll (outside, it added 24 px).
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        horizontalPadding,
                        ios ? AppSpace.s4 : AppSpace.s3,
                        horizontalPadding,
                        AppSpace.s6,
                      ),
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
      ),
    );
  }
}
