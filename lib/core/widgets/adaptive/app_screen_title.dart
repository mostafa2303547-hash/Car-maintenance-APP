import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'platform.dart';

/// A screen's big title with one muted line under it: the iOS large title
/// (34) or the Android headline (28).
class AppScreenTitle extends StatelessWidget {
  const AppScreenTitle({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ios = context.isCupertino;
    final textTheme = Theme.of(context).textTheme;
    final titleStyle = (ios ? AppText.iosLargeTitle : AppText.m3HeadlineLarge)
        .copyWith(color: c.ink);
    final subtitleStyle = (ios ? AppText.iosBody : textTheme.bodyLarge)
        ?.copyWith(color: c.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: titleStyle)),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpace.s1),
          Text(subtitle!, style: subtitleStyle),
        ],
      ],
    );
  }
}
