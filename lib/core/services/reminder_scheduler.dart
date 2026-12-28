import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/language_controller.dart';
import '../data/car_local_store.dart';
import '../data/car_repository.dart';
import '../data/firestore_store.dart';
import '../data/part_repository.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';
import '../models/car.dart';
import '../models/part.dart';
import '../models/part_status.dart';
import '../../l10n/app_localizations.dart';
import 'auth_service.dart';
import 'notification_permission.dart';
import 'notification_service.dart';
import 'reminder_calculator.dart';

/// One notification for one part: the heads-up ([isDueDate] false) or the
/// due reminder.
class ReminderCandidate {
  const ReminderCandidate({
    required this.id,
    required this.partName,
    required this.date,
    required this.isDueDate,
    this.lateKey,
  });

  final int id;
  final String partName;

  /// When to show it. For a late one, the moment the scheduler looked.
  final DateTime date;
  final bool isDueDate;

  /// Set when the part is already due or approaching, so the reminder's day
  /// has passed (or its 9:00 has): it is shown right away, once. The key
  /// names the part's current change cycle, so it is shown again only
  /// after the part is changed and comes round again.
  final String? lateKey;

  bool get isLate => lateKey != null;
}

/// App-wide listener. Screens never call this class.
class ReminderScheduler {
  ReminderScheduler({
    required this._auth,
    required this._firestore,
    required this._localCars,
    required this._notifications,
    required this._permission,
    required this._languageController,
    required this._prefs,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Where the keys of late reminders already shown are kept, on the phone.
  static const shownLateKey = 'shownLateReminders';

  final AuthService _auth;
  final FirebaseFirestore _firestore;
  final CarLocalStore _localCars;
  final NotificationService _notifications;
  final NotificationPermission _permission;
  final LanguageController _languageController;
  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  StreamSubscription<String?>? _authSubscription;
  StreamSubscription<AppUser?>? _userSubscription;
  StreamSubscription<List<Car>>? _carsSubscription;
  final Map<String, StreamSubscription<List<Part>>> _partSubscriptions = {};
  final Map<String, Car> _cars = {};
  final Map<String, List<Part>> _parts = {};

  AppUser? _user;
  bool _refreshing = false;
  bool _refreshAgain = false;
  int _sessionGeneration = 0;

  Future<void> start() async {
    await _notifications.initialize();
    _languageController.addListener(_refreshReminders);
    _authSubscription = _auth.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(String? uid) {
    _sessionGeneration++;
    final generation = _sessionGeneration;
    _clearUserSubscriptions();
    _user = null;
    _cars.clear();
    _parts.clear();
    _refreshReminders();

    if (uid == null) return;

    final store = FirestoreStore(firestore: _firestore, uid: uid);
    final userRepository = UserRepository(store, _localCars);
    final carRepository = CarRepository(store, _localCars);
    final partRepository = PartRepository(store);

    _userSubscription = userRepository.watchUser().listen((user) {
      if (generation != _sessionGeneration) return;
      _user = user;
      _refreshReminders();
    });

    _carsSubscription = carRepository.watchCars().listen((cars) {
      if (generation != _sessionGeneration) return;
      _updateCars(cars, partRepository, generation);
      _refreshReminders();
    });
  }

  void _updateCars(List<Car> cars, PartRepository repository, int generation) {
    final currentIds = cars.map((car) => car.id).toSet();
    final removedIds = _partSubscriptions.keys
        .where((id) => !currentIds.contains(id))
        .toList();

    for (final id in removedIds) {
      final subscription = _partSubscriptions.remove(id);
      if (subscription != null) unawaited(subscription.cancel());
      _parts.remove(id);
    }

    _cars
      ..clear()
      ..addEntries(cars.map((car) => MapEntry(car.id, car)));

    for (final car in cars) {
      if (_partSubscriptions.containsKey(car.id)) continue;
      _partSubscriptions[car.id] = repository.watchParts(car.id).listen((
        parts,
      ) {
        if (generation != _sessionGeneration) return;
        _parts[car.id] = parts;
        _refreshReminders();
      });
    }
  }

  void _refreshReminders() {
    _refreshAgain = true;
    if (_refreshing) return;
    unawaited(_runRefreshes());
  }

  Future<void> _runRefreshes() async {
    _refreshing = true;
    try {
      while (_refreshAgain) {
        _refreshAgain = false;
        await _scheduleCurrentReminders();
      }
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _scheduleCurrentReminders() async {
    final generation = _sessionGeneration;
    final user = _user;
    if (user == null || !user.notificationsEnabled) {
      if (generation == _sessionGeneration) {
        await _notifications.cancelAll();
      }
      return;
    }

    final now = _clock();
    final candidates = buildCandidates(_cars.values, _parts, now: now);
    final readingDate = readingReminderDate(_cars.values, now: now);
    // The odometer reminder keeps its slot; parts share the rest.
    final nearest = keepNearest(
      candidates,
      now: now,
      limit: readingDate == null ? maxScheduled : maxScheduled - 1,
    );
    final shown = _prefs.getStringList(shownLateKey) ?? const <String>[];
    final canShow = await _permission.status() == DevicePermission.granted;
    final late = lateToShow(candidates, shown, canShow: canShow);
    if (generation != _sessionGeneration) return;
    // Only the scheduled ones: a late reminder already in the tray stays.
    await _notifications.cancelScheduled();
    if (generation != _sessionGeneration) return;
    final isArabic = _languageController.isArabic;
    final l10n = lookupAppLocalizations(_languageController.locale);
    String body(ReminderCandidate candidate) =>
        '${candidate.partName}: ${candidate.isDueDate ? l10n.maintenanceDueText : l10n.maintenanceApproachingText}';

    for (final candidate in late) {
      if (generation != _sessionGeneration) return;
      await _notifications.showNow(
        id: candidate.id,
        title: l10n.maintenanceReminderTitle,
        body: body(candidate),
        isArabic: isArabic,
        channelName: l10n.notificationChannelName,
        channelDescription: l10n.notificationChannelDescription,
      );
    }
    if (late.isNotEmpty) {
      await _prefs.setStringList(
        shownLateKey,
        rememberShown(shown, late.map((c) => c.lateKey!)),
      );
    }

    for (final candidate in nearest) {
      if (generation != _sessionGeneration) return;
      await _notifications.schedule(
        id: candidate.id,
        title: l10n.maintenanceReminderTitle,
        body: body(candidate),
        date: candidate.date,
        isArabic: isArabic,
        channelName: l10n.notificationChannelName,
        channelDescription: l10n.notificationChannelDescription,
      );
      if (generation != _sessionGeneration) {
        _refreshReminders();
        return;
      }
    }

    if (readingDate != null) {
      if (generation != _sessionGeneration) return;
      await _notifications.schedule(
        id: readingReminderId,
        title: l10n.readingReminderTitle,
        body: l10n.readingReminderBody,
        date: readingDate,
        repeatMonthly: true,
        isArabic: isArabic,
        channelName: l10n.notificationChannelName,
        channelDescription: l10n.notificationChannelDescription,
      );
      if (generation != _sessionGeneration) _refreshReminders();
    }
  }

  /// Builds each part's reminders using the supplied clock: its heads-up
  /// and due reminder on their days at [reminderHour] while those are ahead,
  /// or one late reminder to show now when the part is already Due (or
  /// Approaching and its heads-up time has passed). Kept pure so reminder
  /// scheduling can be tested without a phone.
  static List<ReminderCandidate> buildCandidates(
    Iterable<Car> cars,
    Map<String, List<Part>> partsByCar, {
    required DateTime now,
  }) {
    const calculator = ReminderCalculator();
    final candidates = <ReminderCandidate>[];
    for (final car in cars) {
      for (final part in partsByCar[car.id] ?? const <Part>[]) {
        if (!ReminderCalculator.hasInterval(part)) continue;
        final reminder = calculator.forPart(part, car, today: now);
        final notifyDate = _atReminderTime(reminder.notifyDate);
        final dueDate = _atReminderTime(reminder.dueDate);
        final dueIsLate =
            reminder.status == PartStatus.due ||
            (dueDate != null && !dueDate.isAfter(now));
        final notifyIsLate =
            !dueIsLate &&
            (reminder.status == PartStatus.approaching ||
                (notifyDate != null && !notifyDate.isAfter(now)));

        if (dueIsLate || notifyIsLate) {
          final kind = dueIsLate ? 'due' : 'notify';
          candidates.add(
            ReminderCandidate(
              id: notificationId('${car.id}:${part.id}:$kind'),
              partName: part.name,
              date: now,
              isDueDate: dueIsLate,
              lateKey:
                  '${car.id}:${part.id}:$kind:${part.lastChangeOdometer}:'
                  '${part.lastChangeDate.millisecondsSinceEpoch}',
            ),
          );
        }
        if (!notifyIsLate && notifyDate != null && notifyDate.isAfter(now)) {
          candidates.add(
            ReminderCandidate(
              id: notificationId('${car.id}:${part.id}:notify'),
              partName: part.name,
              date: notifyDate,
              isDueDate: false,
            ),
          );
        }
        if (!dueIsLate && dueDate != null && dueDate.isAfter(now)) {
          candidates.add(
            ReminderCandidate(
              id: notificationId('${car.id}:${part.id}:due'),
              partName: part.name,
              date: dueDate,
              isDueDate: true,
            ),
          );
        }
      }
    }
    return candidates;
  }

  /// The hour of the day reminders arrive. The calculator gives calendar
  /// days (midnight); nobody wants a reminder at midnight.
  static const reminderHour = 9;

  /// At most this many scheduled notifications (iOS allows 64 pending).
  static const maxScheduled = 60;

  /// The one "update your odometer" reminder, for the whole account.
  static final readingReminderId = notificationId('odometer-reading');

  /// When the "update your odometer" reminder first shows: about a month
  /// after the newest reading of any car, on the reading's day of the month
  /// (29-31 become 28) at [reminderHour]. The phone then repeats it monthly
  /// until a new reading moves it. Always a day and time that repeats, so
  /// Android (first shows on this date) and iOS (first shows on the next
  /// matching day) agree. If that day has passed, the next month's.
  /// Null when there are no cars.
  static DateTime? readingReminderDate(
    Iterable<Car> cars, {
    required DateTime now,
  }) {
    DateTime? newest;
    for (final car in cars) {
      if (newest == null || car.lastReadingDate.isAfter(newest)) {
        newest = car.lastReadingDate;
      }
    }
    if (newest == null) return null;
    final day = math.min(newest.day, 28);
    var months = 1;
    var date = DateTime(newest.year, newest.month + months, day, reminderHour);
    while (!date.isAfter(now)) {
      months++;
      date = DateTime(newest.year, newest.month + months, day, reminderHour);
    }
    return date;
  }

  static DateTime? _atReminderTime(DateTime? day) =>
      day == null ? null : DateTime(day.year, day.month, day.day, reminderHour);

  /// Stable positive notification ID. Does not depend on Dart's process hash.
  static int notificationId(String value) {
    var hash = 0x811c9dc5;
    for (final codeUnit in value.codeUnits) {
      hash = ((hash ^ codeUnit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  /// The late reminders not shown yet, from the keys in [shown]. None when
  /// the phone does not allow notifications ([canShow] false): the phone
  /// would drop them, so they are not marked as shown and come once it does.
  static List<ReminderCandidate> lateToShow(
    List<ReminderCandidate> candidates,
    List<String> shown, {
    bool canShow = true,
  }) {
    if (!canShow) return const [];
    final seen = shown.toSet();
    return candidates
        .where((c) => c.isLate && !seen.contains(c.lateKey))
        .toList();
  }

  /// [shown] plus [added], keeping only the newest [limit] keys.
  static List<String> rememberShown(
    List<String> shown,
    Iterable<String> added, {
    int limit = 500,
  }) {
    final all = [...shown, ...added];
    return all.length <= limit ? all : all.sublist(all.length - limit);
  }

  /// Pure helper so nearest-60 selection can be tested with a fake clock.
  static List<ReminderCandidate> keepNearest(
    List<ReminderCandidate> candidates, {
    required DateTime now,
    int limit = 60,
  }) {
    final upcoming =
        candidates.where((candidate) => candidate.date.isAfter(now)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return upcoming.take(limit).toList();
  }

  /// Looks again, for example when the app comes back to the screen: the
  /// user may have just allowed notifications.
  void refresh() => _refreshReminders();

  void _clearUserSubscriptions() {
    final userSubscription = _userSubscription;
    final carsSubscription = _carsSubscription;
    if (userSubscription != null) unawaited(userSubscription.cancel());
    if (carsSubscription != null) unawaited(carsSubscription.cancel());
    for (final subscription in _partSubscriptions.values) {
      unawaited(subscription.cancel());
    }
    _partSubscriptions.clear();
  }

  Future<void> dispose() async {
    _sessionGeneration++;
    _languageController.removeListener(_refreshReminders);
    await _authSubscription?.cancel();
    _clearUserSubscriptions();
    await _notifications.cancelAll();
  }
}
