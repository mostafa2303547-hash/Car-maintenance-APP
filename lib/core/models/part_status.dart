/// Reminder status of a part or a category, worst last.
/// ReminderCalculator (task 3.1) decides it; StatusChip only shows it.
enum PartStatus {
  /// Category only: it has no parts (grey).
  noParts,

  /// Green.
  notYetDue,

  /// Orange: within notifyPercent of the interval.
  approaching,

  /// Red: km or time limit reached.
  due,
}
