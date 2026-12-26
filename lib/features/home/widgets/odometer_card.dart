import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';

/// The car's odometer on the app's one gradient (brand to brand-deep), with
/// when it was last updated. On iOS it holds the Scan odometer button; on
/// Android that button floats over the screen.
class OdometerCard extends StatelessWidget {
  const OdometerCard({
    super.key,
    required this.km,
    required this.lastReadingDate,
    required this.daysSinceReading,
    this.estimatedKm,
    this.onScan,
  });

  final int km;
  final DateTime lastReadingDate;
  final int? daysSinceReading;

  /// Where the odometer probably is now; the line is hidden when null.
  final int? estimatedKm;

  /// Shows the scan button inside the card when set.
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final ios = context.isCupertino;
    final muted = c.onBrand.withValues(alpha: 0.85);

    final updated = switch (daysSinceReading) {
      0 => l10n.updatedToday,
      1 => l10n.updatedYesterday,
      _ => l10n.updatedOn(formatDate(lastReadingDate, language)),
    };
    final kmText = l10n.kmValue(formatNumber(km, language));

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.s4 + AppSpace.s1,
        AppSpace.s4,
        AppSpace.s4 + AppSpace.s1,
        AppSpace.s4,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ios ? AppRadius.xl : AppRadius.xxl),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [c.brand, c.brandDeep],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.odometerCaption,
                  style: textTheme.labelMedium?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    kmText,
                    style: textTheme.displaySmall?.copyWith(
                      color: c.onBrand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  updated,
                  style: textTheme.bodyMedium?.copyWith(color: muted),
                ),
                if (estimatedKm != null)
                  Text(
                    l10n.estimatedOdometer(
                      formatNumber(estimatedKm!, language),
                    ),
                    style: textTheme.bodyMedium?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          if (onScan != null) ...[
            const SizedBox(height: AppSpace.s3),
            _ScanButton(label: l10n.scanOdometer, onPressed: onScan!),
          ],
        ],
      ),
    );
  }
}

/// The iOS scan button: a see-through white capsule on the gradient.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      height: AppSize.touchIos,
      child: Material(
        color: c.onBrand.withValues(alpha: 0.2),
        shape: StadiumBorder(
          side: BorderSide(color: c.onBrand.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Semantics(
            button: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.photo_camera_rounded,
                  size: AppSize.iconSmall,
                  color: c.onBrand,
                ),
                const SizedBox(width: AppSpace.s2),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: c.onBrand,
                      fontWeight: FontWeight.w600,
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
