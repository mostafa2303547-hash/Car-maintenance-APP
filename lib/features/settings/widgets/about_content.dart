import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_wordmark.dart';
import '../../../l10n/app_localizations.dart';
import '../app_info.dart';

/// The size of the app icon at the top of About, the same in every theme
/// and language.
const kAboutIconSize = 72.0;

/// The body of About under its title: the lockup for the app language, the
/// tagline, the version and what the app does. The lockup and the icon
/// above it follow the current theme, so they always match.
class AboutContent extends StatelessWidget {
  const AboutContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const BrandWordmark(height: 28),
        const SizedBox(height: AppSpace.s3),
        Text(
          l10n.brandTagline,
          textAlign: TextAlign.center,
          style: text.titleSmall?.copyWith(color: c.brandText),
        ),
        const SizedBox(height: AppSpace.s1),
        Text(
          l10n.aboutVersion(kAppVersion),
          textAlign: TextAlign.center,
          style: text.labelMedium?.copyWith(color: c.inkMuted),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          l10n.aboutDescription,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
      ],
    );
  }
}
