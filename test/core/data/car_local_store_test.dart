import 'package:car_maintenance/core/data/car_local_store.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Car car(String id, {String? name, int km = 10000, int? weeklyKm, int day = 1}) {
  return Car(
    id: id,
    name: name ?? 'Car $id',
    currentOdometer: km,
    lastReadingDate: DateTime(2026, 12, day, 9, 30, 15, 123, 456),
    weeklyKm: weeklyKm,
    createdAt: DateTime(2026, 1, day),
  );
}

void main() {
  const uid = 'u1';
  late SharedPreferences prefs;
  late CarLocalStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = CarLocalStore(prefs);
  });

  /// What a restarted app reads: from the phone, not from memory.
  Future<CarLocalStore> reopened() async {
    await pumpEventQueue();
    await prefs.reload();
    return CarLocalStore(prefs);
  }

  List<String> names([String user = uid]) => [
    for (final car in store.readAll(user)) car.name,
  ];

  group('CRUD', () {
    test('nothing saved: an empty list', () {
      expect(store.readAll(uid), isEmpty);
      expect(store.read(uid, 'a'), isNull);
    });

    test('create, then read every field back exactly', () async {
      final saved = car('a', name: 'كورولا "2018"', km: 52000, weeklyKm: 400);
      expect(store.create(uid, saved), isTrue);

      final read = (await reopened()).read(uid, 'a')!;
      expect(read.toMap(), saved.toMap());
      expect(read.id, 'a');
    });

    test('an empty weeklyKm stays empty', () async {
      store.create(uid, car('a'));
      expect((await reopened()).read(uid, 'a')!.weeklyKm, isNull);
    });

    test('create refuses an id that is taken', () {
      store.create(uid, car('a', name: 'First'));
      expect(store.create(uid, car('a', name: 'Second')), isFalse);
      expect(names(), ['First']);
    });

    test('update changes only that car', () async {
      store
        ..create(uid, car('a'))
        ..create(uid, car('b', day: 2));
      expect(store.update(uid, car('a', name: 'New', weeklyKm: 5)), isTrue);

      final after = await reopened();
      expect(after.read(uid, 'a')!.name, 'New');
      expect(after.read(uid, 'a')!.weeklyKm, 5);
      expect(after.read(uid, 'b')!.name, 'Car b');
    });

    test('delete removes only that car', () async {
      store
        ..create(uid, car('a'))
        ..create(uid, car('b', day: 2));
      expect(store.delete(uid, 'a'), isTrue);
      expect((await reopened()).readAll(uid).single.id, 'b');
    });

    test('updating or deleting a missing car does nothing', () {
      store.create(uid, car('a'));
      expect(store.update(uid, car('x')), isFalse);
      expect(store.delete(uid, 'x'), isFalse);
      expect(names(), ['Car a']);
    });

    test('cars are read oldest first', () {
      store
        ..create(uid, car('b', day: 2))
        ..create(uid, car('c', day: 3))
        ..create(uid, car('a'));
      expect(names(), ['Car a', 'Car b', 'Car c']);
    });
  });

  test('quick writes one after another are all kept', () async {
    for (var i = 1; i <= 20; i++) {
      store.create(uid, car('$i', day: i));
    }
    store
      ..update(uid, car('5', name: 'Edited', day: 5))
      ..delete(uid, '6');
    final after = await reopened();
    expect(after.readAll(uid), hasLength(19));
    expect(after.read(uid, '5')!.name, 'Edited');
  });

  test('two users never see each other\'s cars', () async {
    store
      ..create('u1', car('a', name: 'Mine'))
      ..create('u2', car('a', name: 'Theirs'));
    expect(names('u1'), ['Mine']);
    store.clear('u1');
    final after = await reopened();
    expect(after.readAll('u1'), isEmpty);
    expect(after.readAll('u2').single.name, 'Theirs');
  });

  group('damaged data', () {
    for (final text in [
      'not json',
      '{"a": 1}',
      '[{"id": "a"}]',
      '',
      'null',
      '5',
    ]) {
      test('"$text" reads as no cars, and saving works again', () async {
        await prefs.setString(CarLocalStore.keyFor(uid), text);
        expect(store.readAll(uid), isEmpty);
        store.create(uid, car('a'));
        expect(names(), ['Car a']);
      });
    }
  });

  group('changes', () {
    test('fire for each change of that user only', () async {
      var mine = 0;
      final subscription = store.changes(uid).listen((_) => mine++);
      store
        ..create(uid, car('a'))
        ..update(uid, car('a', name: 'New'))
        ..create('u2', car('b'))
        ..delete(uid, 'a');
      await pumpEventQueue();
      expect(mine, 3);
      await subscription.cancel();
    });

    test('saving the same values again is not a change', () async {
      store.create(uid, car('a'));
      await pumpEventQueue();
      var fired = 0;
      final subscription = store.changes(uid).listen((_) => fired++);
      expect(store.replaceAll(uid, [car('a')]), isFalse);
      store.update(uid, car('a'));
      await pumpEventQueue();
      expect(fired, 0);
      await subscription.cancel();
    });
  });
}
