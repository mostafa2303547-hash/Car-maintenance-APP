import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/data/repair_repository.dart';
import '../../../core/models/car.dart';
import '../../../core/models/part_status.dart';
import '../../../core/models/repair.dart';
import '../../../core/services/reminder_calculator.dart';
import 'reminder_source.dart';

/// Home: the selected car with its odometer, its most urgent reminders and
/// its latest repair. Follows [SelectedCarController], so switching cars
/// changes everything here.
class HomeController extends ChangeNotifier {
  HomeController({
    required this._uid,
    required this._selectedCar,
    required this._repairs,
    required ReminderSource reminders,
    DateTime Function()? now,
  }) : _reminderSource = reminders,
       _now = now ?? DateTime.now {
    _selectedCar.addListener(_onSelectedCar);
    _onSelectedCar();
  }

  /// How many reminders Home lists.
  static const topCount = 3;

  final String _uid;
  final SelectedCarController _selectedCar;
  final RepairRepository _repairs;
  final ReminderSource _reminderSource;
  final DateTime Function() _now;

  StreamSubscription<List<Repair>>? _repairsSubscription;
  StreamSubscription<List<UpcomingReminder>>? _remindersSubscription;
  String? _repairsCarId;
  Car? _remindersCar;

  List<UpcomingReminder> _reminders = const [];
  bool _remindersLoaded = false;
  Repair? _latestRepair;
  bool _repairsLoaded = false;
  Object? _error;

  /// Null when the user has no cars.
  Car? get car => _selectedCar.selectedCar;

  /// True until the user's cars have loaded.
  bool get isLoading => _selectedCar.isLoading;

  /// The [topCount] most urgent reminders, most urgent first.
  List<UpcomingReminder> get reminders => _reminders;
  bool get remindersLoaded => _remindersLoaded;

  /// The newest repair of the selected car, or null when it has none.
  Repair? get latestRepair => _latestRepair;
  bool get repairsLoaded => _repairsLoaded;

  Object? get error => _error ?? _selectedCar.error;

  /// Whole days since the last odometer reading: 0 is today, 1 yesterday.
  int? get daysSinceReading {
    final date = car?.lastReadingDate;
    if (date == null) return null;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final days = today.difference(day).inHours ~/ 24;
    return days < 0 ? 0 : days;
  }

  /// The estimate shows only once the last reading is this many days old.
  static const estimateAfterDays = 7;

  /// About where the odometer is now, from km per week, rounded to the
  /// nearest 100 km. Null (nothing to show) without km per week, when the
  /// reading is newer than [estimateAfterDays] days, or when the estimate
  /// adds nothing to the reading.
  int? get estimatedOdometer {
    final car = this.car;
    final days = daysSinceReading;
    if (car == null || days == null || days < estimateAfterDays) return null;
    final km = const ReminderCalculator().estimatedOdometer(
      currentOdometer: car.currentOdometer,
      lastReadingDate: car.lastReadingDate,
      weeklyKm: car.weeklyKm,
      today: _now(),
    );
    if (km == null) return null;
    final rounded = (km / 100).round() * 100;
    return rounded > car.currentOdometer ? rounded : null;
  }

  /// Due first, then Approaching, then Not yet due; then the earliest due
  /// date; then the fewest km left. Keeps at most [count].
  static List<UpcomingReminder> mostUrgent(
    List<UpcomingReminder> reminders, {
    int count = topCount,
  }) {
    int rank(PartStatus status) => switch (status) {
      PartStatus.due => 0,
      PartStatus.approaching => 1,
      PartStatus.notYetDue => 2,
      PartStatus.noParts => 3,
    };
    int compareNullable<T extends Comparable<Object>>(T? a, T? b) {
      if (a == null && b == null) return 0;
      if (a == null) return 1;
      if (b == null) return -1;
      return a.compareTo(b);
    }

    final sorted =
        reminders.where((r) => r.status != PartStatus.noParts).toList()
          ..sort((a, b) {
            final byStatus = rank(a.status).compareTo(rank(b.status));
            if (byStatus != 0) return byStatus;
            final byDate = compareNullable(a.dueDate, b.dueDate);
            if (byDate != 0) return byDate;
            return compareNullable(a.kmLeft, b.kmLeft);
          });
    return sorted.take(count).toList();
  }

  void _onSelectedCar() {
    final car = _selectedCar.selectedCar;
    if (car?.id != _repairsCarId) _watchRepairs(car);
    // A new reading or km per week changes every reminder.
    if (!identical(car, _remindersCar)) _watchReminders(car);
    notifyListeners();
  }

  void _watchRepairs(Car? car) {
    _repairsSubscription?.cancel();
    _repairsSubscription = null;
    _repairsCarId = car?.id;
    _latestRepair = null;
    _repairsLoaded = false;
    if (car == null) return;
    _repairsSubscription = _repairs
        .watchRepairs(car.id)
        .listen(
          (repairs) {
            // The repository gives them newest first.
            _latestRepair = repairs.isEmpty ? null : repairs.first;
            _repairsLoaded = true;
            notifyListeners();
          },
          onError: (Object error) {
            _error = error;
            _repairsLoaded = true;
            notifyListeners();
          },
        );
  }

  void _watchReminders(Car? car) {
    _remindersSubscription?.cancel();
    _remindersSubscription = null;
    final sameCar = car?.id == _remindersCar?.id;
    _remindersCar = car;
    if (!sameCar) {
      _reminders = const [];
      _remindersLoaded = false;
    }
    if (car == null) return;
    _remindersSubscription = _reminderSource
        .watchReminders(_uid, car)
        .listen(
          (reminders) {
            _reminders = mostUrgent(reminders);
            _remindersLoaded = true;
            notifyListeners();
          },
          onError: (Object error) {
            _error = error;
            _remindersLoaded = true;
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _selectedCar.removeListener(_onSelectedCar);
    _repairsSubscription?.cancel();
    _remindersSubscription?.cancel();
    super.dispose();
  }
}
