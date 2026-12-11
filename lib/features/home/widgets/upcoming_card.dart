import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/part_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminder_source.dart';

/// Home's "Upcoming" card: the most urgent reminders, each with its
/// category icon, one line of text and a status chip.
class UpcomingCard extends StatelessWidget {
  const UpcomingCard({
    super.key,
    required this.reminders,
    required this.loaded,
    required this.weeklyKmSet,
    this.onSeeAll,
  });

  final List<UpcomingReminder> reminders;
  final bool loaded;

  /// Without km per week, km reminders show km only, no days.
  final bool weeklyKmSet;

  /// Shows "See all" when set.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Widget child;
    if (!loaded) {
      child = const Padding(
        padding: EdgeInsetsDirectional.all(AppSpace.s4),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    } else if (reminders.isEmpty) {
      child = _InlineEmpty(
        icon: Icons.notifications_none_rounded,
        title: l10n.noRemindersTitle,
        message: l10n.noRemindersMessage,
      );
    } else {
      child = Column(
        children: [
          for (var i = 0; i < reminders.length; i++) ...[
            if (i > 0) const Divider(height: AppSpace.s6),
            _ReminderRow(reminder: reminders[i], weeklyKmSet: weeklyKmSet),
          ],
        ],
      );
    }
    return AppSectionCard(
      title: l10n.upcomingTitle,
      action: onSeeAll == null
          ? null
          : TextButton(onPressed: onSeeAll, child: Text(l10n.seeAll)),
      child: child,
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.reminder, required this.weeklyKmSet});

  final UpcomingReminder reminder;
  final bool weeklyKmSet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    final km = reminder.kmLeft;
    final days = reminder.daysLeft;
    String kmText(int value) => formatNumber(value.abs(), language);

    final text = switch (reminder) {
      UpcomingReminder(status: PartStatus.due, reason: ReminderReason.km)
          when km != null =>
        l10n.reminderDueNowKm(kmText(km)),
      UpcomingReminder(status: PartStatus.due) => l10n.reminderDueNowTime,
      UpcomingReminder(reason: ReminderReason.time) when days != null =>
        l10n.reminderDueInDaysTime(days),
      _ when km != null && days != null && weeklyKmSet =>
        l10n.reminderDueInDaysKm(days, kmText(km)),
      _ when km != null => l10n.reminderKmLeft(kmText(km)),
      _ => '',
    };
    final category =
        builtInCategoryName(l10n, reminder.category) ??
        reminder.customCategoryName ??
        '';

    // With large text the chip moves under the words so nothing is cut.
    final chipBelow = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final chip = StatusChip(status: reminder.status);

    return MergeSemantics(
      child: Row(
        children: [
          Semantics(label: category, child: CategoryIcon(reminder.category)),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.partName, style: textTheme.titleMedium),
                if (text.isNotEmpty)
                  Text(
                    text,
                    style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                if (chipBelow) ...[
                  const SizedBox(height: AppSpace.s1),
                  // The shared chip does not wrap; shrink it to the row.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: chip,
                  ),
                ],
              ],
            ),
          ),
          if (!chipBelow) ...[const SizedBox(width: AppSpace.s2), chip],
        ],
      ),
    );
  }
}

/// A small empty message inside a card.
class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: AppSize.iconTile,
            height: AppSize.iconTile,
            decoration: BoxDecoration(
              color: c.neutralSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: c.inkMuted),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
