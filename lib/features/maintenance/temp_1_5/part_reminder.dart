// TODO(1.5): temporary stand-in, delete when task 1.5 is merged
//
// Becomes ReminderCalculator.forPart(part, car) once 1.5 is merged (see
// MODULE3_BRIEF.md, task 3.1). Only passes values: the math stays in the
// calculator.
import '../../../core/models/car.dart';
import '../../../core/models/part.dart';
import '../../../core/services/reminder_calculator.dart';

/// [part]'s reminder on [car] as of [today].
Reminder reminderForPart(
  ReminderCalculator calculator,
  Part part,
  Car car,
  DateTime today,
) {
  return calculator.calculate(
    intervalKm: part.intervalKm,
    intervalMonths: part.intervalMonths,
    lastChangeOdometer: part.lastChangeOdometer,
    lastChangeDate: part.lastChangeDate,
    notifyPercent: part.notifyPercent,
    currentOdometer: car.currentOdometer,
    lastReadingDate: car.lastReadingDate,
    weeklyKm: car.weeklyKm,
    today: today,
  );
}

/// False for a part with no interval above 0. The part form never saves
/// one, but the calculator would throw for it.
bool hasInterval(Part part) =>
    (part.intervalKm ?? 0) > 0 || (part.intervalMonths ?? 0) > 0;
