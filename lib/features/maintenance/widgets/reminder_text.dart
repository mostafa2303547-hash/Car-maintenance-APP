import '../../../core/services/reminder_calculator.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';

/// The reminder sentence for [reminder], for example
/// "Due in about 53 days (3,000 km left)". The calculator gives the numbers;
/// this only picks the ARB text and formats them.
String reminderText(
  AppLocalizations l10n,
  Reminder reminder,
  String languageCode,
) {
  String number(int value) => formatNumber(value, languageCode);
  return switch (reminder.textKind) {
    ReminderTextKind.kmFirst => l10n.reminderKmFirst(
      reminder.daysLeft!,
      number(reminder.daysLeft!),
      number(reminder.kmLeft!),
    ),
    ReminderTextKind.kmOnlyNoWeeklyKm => l10n.reminderKmLeft(
      number(reminder.kmLeft!),
    ),
    ReminderTextKind.timeFirst => l10n.reminderTimeFirst(
      reminder.daysLeft!,
      number(reminder.daysLeft!),
    ),
    ReminderTextKind.dueKm => l10n.reminderDueKm(number(reminder.kmOver!)),
    ReminderTextKind.dueTime => l10n.reminderDueTime,
  };
}
