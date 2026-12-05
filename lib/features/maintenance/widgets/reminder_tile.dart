import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/part_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminders_controller.dart';
import 'category_name.dart';
import 'reminder_text.dart';

/// One reminder: category icon, part name and category, status chip, the
/// reminder text and a bar showing how much of the interval is used.
/// Put it inside a Card, or between Dividers in a SectionCard.
class ReminderTile extends StatelessWidget {
  const ReminderTile({
    super.key,
    required this.item,
    this.onTap,
    this.padding = const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s3),
  });

  final ReminderItem item;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    final languageCode = context.watch<LanguageController>().languageCode;
    final part = item.part;
    final reminder = item.reminder;
    final barColor = switch (reminder.status) {
      PartStatus.due => c.danger,
      PartStatus.approaching => c.warn,
      _ => c.ok,
    };
    final percentText = formatNumber(
      reminder.usedPercent.round(),
      languageCode,
    );

    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CategoryIcon(part.category),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      part.name,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      categoryDisplayName(
                        l10n,
                        part.category,
                        item.customCategoryName,
                      ),
                      style: textTheme.bodySmall?.copyWith(color: c.inkMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              StatusChip(status: reminder.status),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          Text(
            reminderText(l10n, reminder, languageCode),
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpace.s2),
          Semantics(
            label: l10n.remindersUsedPercent(percentText),
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: reminder.usedPercent / 100,
                color: barColor,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}
