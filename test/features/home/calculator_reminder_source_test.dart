import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_repositories.dart';

void main() {
  final today = DateTime(2026, 6, 1);
  final car = Car(
    id: 'c1',
    name: 'Corolla',
    currentOdometer: 52000,
    lastReadingDate: today,
    weeklyKm: 400,
    createdAt: DateTime(2025, 1, 1),
  );
  Part part(String id, String category, {int? intervalKm = 5000}) => Part(
    id: id,
    name: 'Part $id',
    category: category,
    intervalKm: intervalKm,
    lastChangeOdometer: 50000,
    lastChangeDate: DateTime(2026, 1, 1),
  );

  late FakeRepositories repositories;
  late CalculatorReminderSource source;

  setUp(() {
    repositories = FakeRepositories();
    source = CalculatorReminderSource(repositories, now: () => today);
  });

  test(
    'runs each part through ReminderCalculator (the required case)',
    () async {
      repositories.maintenance.seed(
        'c1',
        parts: [part('oil', BuiltInCategories.oilFilter)],
      );
      final reminders = await source.watchReminders('uid', car).first;

      final oil = reminders.single;
      expect(oil.partId, 'oil');
      expect(oil.partName, 'Part oil');
      expect(oil.status, PartStatus.notYetDue);
      expect(oil.reason, ReminderReason.km);
      expect(oil.kmLeft, 3000);
      expect(oil.daysLeft, 53);
      expect(oil.dueDate, DateTime(2026, 7, 24));
      expect(oil.customCategoryName, isNull);
    },
  );

  test('custom categories give their name; orphans and bad parts are left '
      'out', () async {
    repositories.maintenance.seed(
      'c1',
      categories: const [Category(id: 'gear', name: 'Gearbox')],
      parts: [
        part('atf', 'gear'),
        part('orphan', 'deleted-category'),
        part('none', BuiltInCategories.tyres, intervalKm: null),
      ],
    );
    final reminders = await source.watchReminders('uid', car).first;
    expect(reminders.map((r) => r.partId), ['atf']);
    expect(reminders.single.customCategoryName, 'Gearbox');
  });

  test('only the given car\'s parts, and again after every change', () async {
    repositories.maintenance.seed(
      'c2',
      parts: [part('other', BuiltInCategories.brakes)],
    );
    final updates = <List<UpcomingReminder>>[];
    final subscription = source.watchReminders('uid', car).listen(updates.add);
    await pumpEventQueue();
    expect(updates.last, isEmpty);

    repositories.maintenance.addPart('c1', part('', BuiltInCategories.brakes));
    await pumpEventQueue();
    expect(updates.last.single.category, BuiltInCategories.brakes);
    await subscription.cancel();
  });

  test('forPart passes the part and car values to calculate', () {
    const calculator = ReminderCalculator();
    final viaPart = calculator.forPart(
      part('oil', BuiltInCategories.oilFilter),
      car,
      today: today,
    );
    expect(viaPart.kmLeft, 3000);
    expect(viaPart.notifyAtKm, 54500);
    expect(viaPart.usedPercent, 40);
    expect(viaPart.daysLeft, 53);
    expect(
      ReminderCalculator.hasInterval(
        part('x', BuiltInCategories.tyres, intervalKm: null),
      ),
      isFalse,
    );
  });
}
