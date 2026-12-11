import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'platform.dart';

/// A group of rows, as in settings and car lists:
/// - iOS 26: one `surface` block, radius 16, hairlines between rows.
/// - Android 12+: `surfaceHigh` rows with 2px gaps, radius 24 outside.
class AppListGroup extends StatelessWidget {
  const AppListGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ios = context.isCupertino;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          ios
              ? Divider(height: 1, thickness: 1, color: c.line)
              : const SizedBox(height: 2),
        );
      }
      rows.add(
        ios
            ? children[i]
            : ColoredBox(color: c.surfaceHigh, child: children[i]),
      );
    }
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(ios ? AppRadius.lg : AppRadius.xl),
      child: ios ? ColoredBox(color: c.surface, child: column) : column,
    );
  }
}

/// One row of an [AppListGroup]: leading tile, title, optional subtitle,
/// optional trailing widget. The whole row is the tap target. On iOS a
/// tappable row without a trailing widget shows a chevron.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Title in `danger` (Log out, Delete).
  final bool destructive;

  /// iOS only: show a chevron when the row opens something.
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ios = context.isCupertino;
    final textTheme = Theme.of(context).textTheme;
    final chevron = ios && showChevron && onTap != null && !destructive
        ? Icon(
            Icons.chevron_right_rounded,
            size: AppSize.iconSmall,
            color: c.inkMuted,
          )
        : null;
    final titleStyle = (ios ? AppText.iosBody : textTheme.titleMedium)
        ?.copyWith(color: destructive ? c.danger : c.ink);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: ios ? 52 : 64),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.s4,
              vertical: AppSpace.s2,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: AppSpace.s3),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: titleStyle),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpace.s2),
                  trailing!,
                ],
                if (chevron != null) ...[
                  const SizedBox(width: AppSpace.s1),
                  chevron,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app icon in a row's tile spot, rounded like an app icon and the
/// same size as [AppIconTile]. Decorative: the row's title says what it is.
class AppIconImageTile extends StatelessWidget {
  const AppIconImageTile(
    this.asset, {
    super.key,
    this.small = false,
    this.size,
  });

  final String asset;
  final bool small;

  /// Overrides the tile size, e.g. a larger icon in a dialog.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final side = size ?? (small ? 32.0 : AppSize.iconTile);
    // An app icon's corners are about 22% of its side.
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(side * 0.225),
        child: Image.asset(asset, width: side, height: side, fit: BoxFit.cover),
      ),
    );
  }
}

/// The rounded tile behind a row's icon: `brandSoft` with a `brandText`
/// icon. Smaller (32) in iOS lists.
class AppIconTile extends StatelessWidget {
  const AppIconTile(this.icon, {super.key, this.small = false});

  final IconData icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = small ? 32.0 : AppSize.iconTile;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(small ? 9 : AppRadius.md),
      ),
      child: Icon(
        icon,
        size: small ? AppSize.iconSmall : AppSize.icon,
        color: c.brandText,
      ),
    );
  }
}
