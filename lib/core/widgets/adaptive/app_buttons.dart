import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'glass.dart';
import 'platform.dart';

/// Capsule on iOS; on Android a capsule that morphs to `radius-lg` while
/// pressed (Material 3 Expressive).
WidgetStateProperty<OutlinedBorder> _capsule(bool ios) {
  return WidgetStateProperty.resolveWith(
    (states) => !ios && states.contains(WidgetState.pressed)
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          )
        : const StadiumBorder(),
  );
}

/// The one main action of a screen: a full-width filled capsule, 50 high on
/// iOS and 56 on Android. While [isLoading] it keeps its colour, shows a
/// spinner and ignores taps. [destructive] makes it red (danger), for an
/// action that cannot be undone, such as deleting the account.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final c = context.colors;
    final fill = destructive ? c.danger : c.brand;
    final onFill = destructive ? c.onDanger : c.onBrand;
    final style = FilledButton.styleFrom(
      minimumSize: Size.fromHeight(
        ios ? AppSize.buttonIos : AppSize.buttonAndroid,
      ),
      textStyle: ios ? AppText.iosButton : AppText.m3Button,
      backgroundColor: destructive ? fill : null,
      foregroundColor: destructive ? onFill : null,
      disabledBackgroundColor: isLoading ? fill : null,
      disabledForegroundColor: isLoading ? onFill : null,
      animationDuration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
    ).copyWith(shape: _capsule(ios));
    return FilledButton(
      style: style,
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox.square(
              dimension: AppSize.icon,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: 2.5,
                semanticsLabel: label,
                valueColor: AlwaysStoppedAnimation(onFill),
              ),
            )
          : Text(label, textAlign: TextAlign.center),
    );
  }
}

/// A second action next to the main one: a glass capsule on iOS, a tonal
/// capsule on Android. Full width.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: AppSpace.s2)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    if (ios) {
      return _GlassButton(
        onPressed: onPressed,
        height: AppSize.buttonIos,
        expand: true,
        foreground: context.colors.brandText,
        textStyle: AppText.iosButton,
        child: content,
      );
    }
    return FilledButton.tonal(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSize.buttonAndroid),
        textStyle: AppText.m3Button,
      ).copyWith(shape: _capsule(false)),
      onPressed: onPressed,
      child: content,
    );
  }
}

/// A text-only action in `brandText`: links such as "Forgot password?".
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.inline = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// No side padding, so the text lines up with the fields above it. The
  /// tap target keeps its full height.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final touch = ios ? AppSize.touchIos : AppSize.touch;
    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: Size(inline ? 0 : touch, touch),
        padding: inline ? EdgeInsets.zero : null,
        textStyle: ios ? AppText.iosLink : null,
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// A small capsule with an icon and a word, such as the language switch:
/// glass on iOS, outlined on Android.
class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ios = context.isCupertino;
    final textTheme = Theme.of(context).textTheme;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSize.iconSmall),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
    if (ios) {
      return _GlassButton(
        onPressed: onPressed,
        height: 36,
        foreground: context.colors.ink,
        textStyle: textTheme.labelLarge,
        horizontalPadding: 14,
        child: row,
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSize.touch, 40),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s4),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: row,
    );
  }
}

/// Back to the previous screen: a glass circle with a chevron on iOS, a
/// plain arrow on Android. Both mirror in Arabic.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  /// Defaults to closing the current screen.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tooltip = MaterialLocalizations.of(context).backButtonTooltip;
    final onTap = onPressed ?? () => Navigator.maybePop(context);
    if (!context.isCupertino) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: const Icon(Icons.arrow_back_rounded),
      );
    }
    return Tooltip(
      message: tooltip,
      child: _GlassButton(
        onPressed: onTap,
        height: AppSize.touchIos,
        width: AppSize.touchIos,
        foreground: context.colors.ink,
        horizontalPadding: 0,
        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      ),
    );
  }
}

/// An icon action in a screen's top row: a glass circle on iOS, a plain
/// icon button on Android. [tooltip] is also its spoken label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (!context.isCupertino) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
      );
    }
    return Tooltip(
      message: tooltip,
      child: _GlassButton(
        onPressed: onPressed,
        height: AppSize.touchIos,
        width: AppSize.touchIos,
        foreground: context.colors.ink,
        horizontalPadding: 0,
        child: Icon(icon, size: AppSize.icon),
      ),
    );
  }
}

/// A glass capsule that behaves like a button (focus, semantics, tap
/// target of at least 44).
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.onPressed,
    required this.height,
    required this.foreground,
    required this.child,
    this.width,
    this.expand = false,
    this.textStyle,
    this.horizontalPadding = AppSpace.s4,
  });

  final VoidCallback? onPressed;
  final double height;
  final double? width;
  final bool expand;
  final Color foreground;
  final TextStyle? textStyle;
  final double horizontalPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = GlassSurface(
      child: SizedBox(
        height: height,
        width: expand ? double.infinity : width,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: horizontalPadding,
          ),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: foreground,
        textStyle: textStyle,
        padding: EdgeInsets.zero,
        minimumSize: Size(
          width ?? AppSize.touchIos,
          height < AppSize.touchIos ? AppSize.touchIos : height,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: expand ? SizedBox(width: double.infinity, child: glass) : glass,
    );
  }
}
