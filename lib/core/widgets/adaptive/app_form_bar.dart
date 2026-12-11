import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'app_buttons.dart';
import 'glass.dart';
import 'platform.dart';

/// The top bar of a form or list screen:
/// - iOS 26: a glass capsule with a close circle, the centred title and a
///   check that saves ([onSave]) or a custom [trailing] button.
/// - Android 12+: the back arrow and the title.
class AppFormBar extends StatelessWidget {
  const AppFormBar({
    super.key,
    required this.title,
    this.onSave,
    this.saveTooltip,
    this.trailing,
    this.showClose = true,
  });

  final String title;

  /// iOS: the check button. Android saves with the main button only.
  final VoidCallback? onSave;
  final String? saveTooltip;

  /// Replaces the iOS check, for example an add button. Shown on Android
  /// too.
  final Widget? trailing;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!context.isCupertino) {
      return SizedBox(
        height: AppSize.touch,
        child: Row(
          children: [
            if (showClose) const AppBackButton(),
            if (showClose) const SizedBox(width: AppSpace.s1),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 22),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      );
    }
    final closeTooltip = MaterialLocalizations.of(context).closeButtonTooltip;
    final side =
        trailing ??
        (onSave == null
            ? null
            : IconButton(
                tooltip: saveTooltip,
                onPressed: onSave,
                icon: Icon(Icons.check_rounded, color: c.brandText),
              ));
    return GlassSurface(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
      child: SizedBox(
        height: AppSize.touchIos + 8,
        child: Row(
          children: [
            SizedBox(
              width: AppSize.touch,
              child: showClose
                  ? IconButton(
                      tooltip: closeTooltip,
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(Icons.close_rounded, color: c.ink),
                    )
                  : null,
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppText.iosInlineTitle.copyWith(color: c.ink),
                ),
              ),
            ),
            SizedBox(width: AppSize.touch, child: side),
          ],
        ),
      ),
    );
  }
}
