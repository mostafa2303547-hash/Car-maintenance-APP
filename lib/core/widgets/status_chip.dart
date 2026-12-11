import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/part_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// A part's or a category's reminder status: colour, icon and word together,
/// so red and green are never told apart by colour alone.
/// The chip never decides the status: the controller gets it from
/// ReminderCalculator.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final PartStatus status;

  static const _height = 26.0;
  static const _iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.colors;
    final (color, ground, icon, label) = switch (status) {
      PartStatus.notYetDue => (
        c.ok,
        c.okSoft,
        Icons.check_circle_rounded,
        l10n.statusNotYetDue,
      ),
      PartStatus.approaching => (
        c.warn,
        c.warnSoft,
        Icons.schedule_rounded,
        l10n.statusApproaching,
      ),
      PartStatus.due => (
        c.danger,
        c.dangerSoft,
        Icons.error_rounded,
        l10n.statusDue,
      ),
      PartStatus.noParts => (
        c.neutral,
        c.neutralSoft,
        Icons.radio_button_unchecked_rounded,
        l10n.statusNoParts,
      ),
    };

    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s2),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: _iconSize, color: color),
          const SizedBox(width: AppSpace.s1),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
