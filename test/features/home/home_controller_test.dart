import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/models/app_user.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/features/home/controllers/home_controller.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_car_repository.dart';
import '../../fakes/fake_reading_repository.dart';
import '../../fakes/fake_reminder_source.dart';
import '../../fakes/fake_repair_repository.dart';
import '../../fakes/fake_user_repository.dart';

Car car(
  String id, {
  int km = 52000,
  DateTime? readingDate,
  int? weeklyKm = 400,
}) => Car(
  id: id,
  name: 'Car $id',
  currentOdometer: km,
  lastReadingDate: readingDate ?? DateTime(2026, 12, 7, 9),
  weeklyKm: weeklyKm,
  createdAt: DateTime(2026, 1, 1),
);

UpcomingReminder reminder(
  String id,
  PartStatus status, {
  int? kmLeft,
  DateTime? dueDate,
}) => UpcomingReminder(
  partId: id,
  partName: 'Part $id',
  category: 'oilFilter',
  status: status,
  reason: ReminderReason.km,
  kmLeft: kmLeft,
  dueDate: dueDate,
);

Repair repair(String id, DateTime date) => Repair(
  id: id,
  title: 'Repair $id',
  category: 'brakes',
  date: date,
  odometer: 51900,
  costEgp: 1250,
);

void main() {
  group('mostUrgent', () {
    test('Due, then Approaching, then Not yet due; keeps 3', () {
      final sorted = HomeController.mostUrgent([
        reminder('green', PartStatus.notYetDue, kmLeft: 100),
        reminder('orange', PartStatus.approaching, kmLeft: 400),
        reminder('none', PartStatus.noParts),
        reminder('red', PartStatus.due, kmLeft: -50),
        reminder('green2', PartStatus.notYetDue, kmLeft: 5000),
      ]);
      expect(sorted.map((r) => r.partId), ['red', 'orange', 'green']);
    });

    test('same status: earliest due date, then fewest km left', () {
      final sorted = HomeController.mostUrgent([
        reminder('late', PartStatus.approaching, dueDate: DateTime(2027, 3)),
        reminder('kmOnly', PartStatus.approaching, kmLeft: 300),
        reminder('soon', PartStatus.approaching, dueDate: DateTime(2027, 1)),
        reminder('kmFewer', PartStatus.approaching, kmLeft: 100),
      ], count: 4);
      expect(sorted.map((r) => r.partId), [
        'soon',
        'late',
        'kmFewer',
        'kmOnly',
      ]);
    });
  });

  group('with the selected car', () {
    late FakeAuthService auth;
    late FakeCarRepository cars;
    late FakeRepairRepository repairs;
    late FakeReminderSource reminders;
    late SelectedCarController selected;
    late HomeController controller;

    setUp(() async {
      auth = FakeAuthService();
      cars = FakeCarRepository(cars: [car('a'), car('b', km: 80000)]);
      repairs = FakeRepairRepository();
      repairs.repairs['a'] = [
        repair('old', DateTime(2026, 10, 1)),
        repair('new', DateTime(2026, 11, 12)),
      ];
      reminders = FakeReminderSource({
        'a': [
          reminder('ok', PartStatus.notYetDue, kmLeft: 3000),
          reminder('due', PartStatus.due, kmLeft: 0),
        ],
      });
      final users = FakeUserRepository(
        user: const AppUser(id: 'u1', name: 'Eyad', email: 'e@x.com'),
      );
      selected = SelectedCarController(auth, (_) => cars, (_) => users);
      controller = HomeController(
        uid: 'u1',
        selectedCar: selected,
        repairs: repairs,
        reminders: reminders,
        now: () => DateTime(2026, 12, 8, 1),
      );
      auth.emitAuthState('u1');
      await pumpEventQueue();
    });

    tearDown(() {
      controller.dispose();
      selected.dispose();
      auth.close();
    });

    test('shows the car, its newest repair and sorted reminders', () {
      expect(controller.car?.id, 'a');
      expect(controller.latestRepair?.id, 'new');
      expect(controller.repairsLoaded, isTrue);
      expect(controller.reminders.map((r) => r.partId), ['due', 'ok']);
      expect(controller.remindersLoaded, isTrue);
      expect(controller.error, isNull);
    });

    test('a reading yesterday evening counts as 1 day', () {
      expect(controller.daysSinceReading, 1);
    });

    test('switching cars switches the repair and the reminders', () async {
      selected.select('b');
      await pumpEventQueue();
      expect(controller.car?.id, 'b');
      expect(controller.latestRepair, isNull);
      expect(controller.repairsLoaded, isTrue);
      expect(controller.reminders, isEmpty);
      expect(reminders.watched.last.id, 'b');
    });

    test('a new repair shows at once', () async {
      repairs.addRepair('a', repair('x', DateTime(2026, 12, 1)));
      await pumpEventQueue();
      expect(controller.latestRepair?.title, 'Repair x');
    });

    test('a new reading reloads the reminders for the same car', () async {
      final before = reminders.watched.length;
      FakeReadingRepository(cars)
          .addReading(car('a'), 52500, ReadingSource.manual);
      await pumpEventQueue();
      expect(reminders.watched.length, before + 1);
      expect(reminders.watched.last.currentOdometer, 52500);
      expect(controller.reminders, isNotEmpty);
    });

    test('with no cars nothing is loaded', () async {
      await cars.deleteCar('a');
      await cars.deleteCar('b');
      await pumpEventQueue();
      expect(controller.car, isNull);
      expect(controller.latestRepair, isNull);
      expect(controller.reminders, isEmpty);
    });
  });

  test('a failing reminder stream sets the error', () async {
    final auth = FakeAuthService();
    final users = FakeUserRepository(
      user: const AppUser(id: 'u1', name: 'Eyad', email: 'e@x.com'),
    );
    final cars = FakeCarRepository(cars: [car('a')]);
    final selected = SelectedCarController(auth, (_) => cars, (_) => users);
    final controller = HomeController(
      uid: 'u1',
      selectedCar: selected,
      repairs: FakeRepairRepository(),
      reminders: FakeReminderSource()..error = StateError('offline'),
    );
    auth.emitAuthState('u1');
    await pumpEventQueue();
    expect(controller.error, isA<StateError>());
    expect(controller.remindersLoaded, isTrue);
    controller.dispose();
    selected.dispose();
    await auth.close();
  });

  group('estimatedOdometer', () {
    /// Car 'a' read at 52,000 km on 7 Dec 2026; Home opened on [now].
    Future<int?> estimate(DateTime now, {int? weeklyKm = 400}) async {
      final auth = FakeAuthService();
      final users = FakeUserRepository(
        user: const AppUser(id: 'u1', name: 'Eyad', email: 'e@x.com'),
      );
      final cars = FakeCarRepository(cars: [car('a', weeklyKm: weeklyKm)]);
      final selected = SelectedCarController(auth, (_) => cars, (_) => users);
      final controller = HomeController(
        uid: 'u1',
        selectedCar: selected,
        repairs: FakeRepairRepository(),
        reminders: FakeReminderSource(),
        now: () => now,
      );
      auth.emitAuthState('u1');
      await pumpEventQueue();
      final km = controller.estimatedOdometer;
      controller.dispose();
      selected.dispose();
      await auth.close();
      return km;
    }

    test('30 days at 400 km a week: 53,714 rounded to 53,700', () async {
      expect(await estimate(DateTime(2027, 1, 6, 10)), 53700);
    });

    test('shows from 7 days after the reading', () async {
      // 400 km in 7 days: 52,400.
      expect(await estimate(DateTime(2026, 12, 14, 8)), 52400);
    });

    test('hidden when the reading is under 7 days old', () async {
      expect(await estimate(DateTime(2026, 12, 13, 22)), isNull);
    });

    test('hidden without km per week', () async {
      expect(await estimate(DateTime(2027, 1, 6), weeklyKm: null), isNull);
      expect(await estimate(DateTime(2027, 1, 6), weeklyKm: 0), isNull);
    });

    test('hidden when rounding leaves it at the reading', () async {
      // 7 km a week for 30 days is 30 km: rounds back to 52,000.
      expect(await estimate(DateTime(2027, 1, 6), weeklyKm: 7), isNull);
    });
  });
}
