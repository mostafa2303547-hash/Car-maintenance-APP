// The real repositories over the phone's store and an in-memory Firestore
// (test/fakes/fake_firestore.dart): saving offline, syncing when the
// internet is back, and the two copies never disagreeing for good.
import 'dart:async';

import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/data/car_local_store.dart';
import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_firestore.dart';
import '../../fakes/fake_user_repository.dart';

const uid = 'u1';

Car newCar(String name, {int day = 1, int km = 10000, int? weeklyKm}) => Car(
  id: '',
  name: name,
  currentOdometer: km,
  lastReadingDate: DateTime(2026, 12, day),
  weeklyKm: weeklyKm,
  createdAt: DateTime(2026, 12, day),
);

String pathOf(String carId, [String user = uid]) => 'users/$user/cars/$carId';

void main() {
  late SharedPreferences prefs;
  late FakeFirestore firestore;
  late CarLocalStore local;
  late Repositories repositories;
  late CarRepository cars;
  late List<List<String>> shown;
  final subscriptions = <StreamSubscription<Object?>>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    firestore = FakeFirestore();
    local = CarLocalStore(prefs);
    repositories = Repositories(firestore, local);
    cars = repositories.car(uid);
    shown = [];
  });

  tearDown(() async {
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    subscriptions.clear();
  });

  /// Listens as a screen does; [shown] gets the names of every list.
  Future<void> watch([CarRepository? repository]) async {
    subscriptions.add(
      (repository ?? cars).watchCars().listen(
        (list) => shown.add([for (final car in list) car.name]),
      ),
    );
    await pumpEventQueue();
  }

  List<String> onPhone([String user = uid]) => [
    for (final car in local.readAll(user)) car.name,
  ];
  List<Object?> onServer([String user = uid]) => [
    for (final MapEntry(:key, :value) in firestore.server.entries)
      if (key.startsWith('users/$user/cars/') && key.split('/').length == 4)
        value['name'],
  ];

  group('offline', () {
    test('an added car is on the phone at once, on the server later', () async {
      firestore.online = false;
      await watch();
      final id = cars.addCar(newCar('Corolla', weeklyKm: 400));
      expect(onPhone(), ['Corolla']);
      await pumpEventQueue();
      expect(shown.last, ['Corolla']);
      expect(onServer(), isEmpty);

      firestore.online = true;
      await pumpEventQueue();
      expect(firestore.server[pathOf(id)]!['weeklyKm'], 400);
      expect(
        firestore.server.keys.where(
          (p) => p.startsWith('${pathOf(id)}/readings/'),
        ),
        hasLength(1),
      );
      expect(onPhone(), ['Corolla']);
    });

    test('edits sync, and the last one wins', () async {
      final id = cars.addCar(newCar('Corolla', weeklyKm: 400));
      await watch();
      firestore.online = false;
      for (final name in ['One', 'Two', 'Three']) {
        cars.updateCar(
          local.read(uid, id)!.copyWith(name: name, weeklyKm: () => null),
        );
      }
      await pumpEventQueue();
      expect(onPhone(), ['Three']);
      expect(onServer(), ['Corolla']);

      firestore.online = true;
      await pumpEventQueue();
      expect(onServer(), ['Three']);
      expect(firestore.server[pathOf(id)]!['weeklyKm'], isNull);
      expect(onPhone(), ['Three']);
    });

    test('a deleted car goes with its parts, and stays gone', () async {
      final id = cars.addCar(newCar('Corolla'));
      cars.addCar(newCar('Lancer', day: 2));
      firestore.changeOnServer('${pathOf(id)}/parts/p1', {'name': 'Oil'});
      await watch();
      firestore.online = false;
      await cars.deleteCar(id);
      await pumpEventQueue();
      expect(onPhone(), ['Lancer']);
      expect(onServer(), ['Corolla', 'Lancer']);

      firestore.online = true;
      await pumpEventQueue();
      expect(onPhone(), ['Lancer']);
      expect(firestore.server.keys.where((p) => p.contains(id)), isEmpty);
    });

    test('added, edited and deleted before the internet is back', () async {
      firestore.online = false;
      await watch();
      final id = cars.addCar(newCar('Corolla'));
      cars.updateCar(local.read(uid, id)!.copyWith(name: 'New'));
      await cars.deleteCar(id);
      firestore.online = true;
      await pumpEventQueue();
      expect(onPhone(), isEmpty);
      expect(onServer(), isEmpty);
    });

    test('cars and changes are there after a restart, then sync', () async {
      firestore.online = false;
      cars.addCar(newCar('Corolla'));
      await pumpEventQueue();
      await prefs.reload();

      local = CarLocalStore(prefs);
      await watch(Repositories(firestore, local).car(uid));
      expect(shown.first, ['Corolla']);
      firestore.online = true;
      await pumpEventQueue();
      expect(onServer(), ['Corolla']);
      expect(onPhone(), ['Corolla']);
    });

    test('a failed delete deletes nothing on the phone', () async {
      final id = cars.addCar(newCar('Corolla'));
      await pumpEventQueue();
      firestore.failReads = true;
      await expectLater(cars.deleteCar(id), throwsException);
      expect(onPhone(), ['Corolla']);
    });
  });

  group('changes from the cloud', () {
    Map<String, dynamic> document(String name) => newCar(name).toMap();

    test('are copied to the phone', () async {
      await watch();
      expect(shown, [<String>[]]);
      firestore.changeOnServer(pathOf('x'), document('Added'));
      await pumpEventQueue();
      expect(onPhone(), ['Added']);
      firestore.changeOnServer(pathOf('x'), document('Edited'));
      await pumpEventQueue();
      expect(onPhone(), ['Edited']);
      firestore.changeOnServer(pathOf('x'), null);
      await pumpEventQueue();
      expect(onPhone(), isEmpty);
      expect(shown.last, isEmpty);
    });

    test('cars from before this version fill the phone', () async {
      firestore.changeOnServer(pathOf('x'), document('Old'));
      await watch();
      expect(shown.first, ['Old']);
      expect(onPhone(), ['Old']);
    });

    test('are never written back: no upload follows a download', () async {
      await watch();
      firestore.online = false;
      firestore.sendLateSnapshot({
        pathOf('x'): {
          ...document('Added'),
          'createdAt': Timestamp.now(),
          'lastReadingDate': Timestamp.now(),
        },
      }, isFromCache: false);
      await pumpEventQueue();
      expect(onPhone(), ['Added']);
      expect(firestore.queuedWrites, 0);
    });

    test('an empty cached copy does not wipe the phone', () async {
      cars.addCar(newCar('Corolla'));
      await pumpEventQueue();
      firestore
        ..online = false
        ..clearCache();
      await watch();
      expect(onPhone(), ['Corolla']);
      expect(shown, [
        ['Corolla'],
      ]);
    });

    test(
      'a car the server no longer has goes, once the server says so',
      () async {
        cars.addCar(newCar('Corolla'));
        await pumpEventQueue();
        firestore
          ..online = false
          ..server.clear()
          ..clearCache();
        await watch();
        expect(onPhone(), ['Corolla']);
        firestore.online = true;
        await pumpEventQueue();
        expect(onPhone(), isEmpty);
      },
    );
  });

  group('an old cached snapshot that arrives late', () {
    late String id;
    late Map<String, Map<String, dynamic>> before;

    setUp(() async {
      id = cars.addCar(newCar('Corolla'));
      await watch();
      before = firestore.view;
      firestore.online = false;
    });

    Future<void> arriveLate() {
      firestore.sendLateSnapshot(before, isFromCache: true);
      return pumpEventQueue();
    }

    test('does not undo an edit', () async {
      cars.updateCar(local.read(uid, id)!.copyWith(name: 'New'));
      await arriveLate();
      expect(onPhone(), ['New']);
    });

    test('does not remove an added car', () async {
      cars.addCar(newCar('Lancer', day: 2));
      await arriveLate();
      expect(onPhone(), ['Corolla', 'Lancer']);
    });

    test('does not bring back a deleted car', () async {
      await cars.deleteCar(id);
      await arriveLate();
      expect(onPhone(), isEmpty);
    });
  });

  group('a change the server refuses is undone on the phone', () {
    test('an added car', () async {
      await watch();
      firestore.refuseWrites = true;
      cars.addCar(newCar('Corolla'));
      expect(onPhone(), ['Corolla']);
      await pumpEventQueue();
      expect(onPhone(), isEmpty);
    });

    test('an edit, a reading and a delete', () async {
      final id = cars.addCar(newCar('Corolla'));
      await watch();
      firestore.refuseWrites = true;

      cars.updateCar(local.read(uid, id)!.copyWith(name: 'New'));
      await pumpEventQueue();
      expect(onPhone(), ['Corolla']);

      repositories
          .reading(uid)
          .addReading(local.read(uid, id)!, 12000, ReadingSource.manual);
      await pumpEventQueue();
      expect(local.read(uid, id)!.currentOdometer, 10000);

      await cars.deleteCar(id);
      await pumpEventQueue();
      expect(onPhone(), ['Corolla']);
    });
  });

  group('odometer', () {
    test('a reading updates the car on the phone and the server', () async {
      final id = cars.addCar(newCar('Corolla'));
      await watch();
      firestore.online = false;
      repositories
          .reading(uid)
          .addReading(local.read(uid, id)!, 12500, ReadingSource.camera);
      final saved = local.read(uid, id)!;
      expect(saved.currentOdometer, 12500);
      expect(saved.lastReadingDate.isAfter(DateTime(2026, 12, 1)), isTrue);

      firestore.online = true;
      await pumpEventQueue();
      expect(firestore.server[pathOf(id)]!['currentOdometer'], 12500);
      expect(
        local.read(uid, id)!.lastReadingDate,
        (firestore.server[pathOf(id)]!['lastReadingDate'] as Timestamp)
            .toDate(),
      );
    });

    test('editing a car never changes its odometer', () async {
      final id = cars.addCar(newCar('Corolla'));
      final stale = local.read(uid, id)!;
      repositories.reading(uid).addReading(stale, 12500, ReadingSource.manual);
      cars.updateCar(stale.copyWith(name: 'New'));
      final saved = local.read(uid, id)!;
      expect((saved.name, saved.currentOdometer), ('New', 12500));
    });

    test('a lower reading changes nothing', () async {
      final id = cars.addCar(newCar('Corolla'));
      expect(
        () => repositories
            .reading(uid)
            .addReading(local.read(uid, id)!, 9000, ReadingSource.manual),
        throwsArgumentError,
      );
      expect(local.read(uid, id)!.currentOdometer, 10000);
    });
  });

  test('updating a car that is not on the phone does not add it', () async {
    cars.updateCar(newCar('Ghost').copyWith(id: 'ghost'));
    await pumpEventQueue();
    expect(onPhone(), isEmpty);
    expect(onServer(), isEmpty);
  });

  group('accounts', () {
    test('deleting the account clears only that user\'s cars', () async {
      cars.addCar(newCar('Mine'));
      repositories.car('u2').addCar(newCar('Theirs'));
      await watch();
      await repositories.user(uid).deleteAccountData();
      await pumpEventQueue();
      expect(prefs.containsKey(CarLocalStore.keyFor(uid)), isFalse);
      expect(onServer(), isEmpty);
      expect(onPhone('u2'), ['Theirs']);
      expect(onServer('u2'), ['Theirs']);
    });

    test('offline, deleting the account keeps the cars', () async {
      cars.addCar(newCar('Mine'));
      await pumpEventQueue();
      firestore.online = false;
      await expectLater(
        repositories.user(uid).deleteAccountData(),
        throwsException,
      );
      expect(onPhone(), ['Mine']);
    });

    test('SelectedCarController follows the signed-in user', () async {
      final auth = FakeAuthService();
      final controller = SelectedCarController(
        auth,
        repositories.car,
        (_) => FakeUserRepository(),
      );
      cars.addCar(newCar('Mine'));
      repositories.car('u2').addCar(newCar('Theirs'));
      await pumpEventQueue();
      firestore.online = false;

      auth.emitAuthState(uid);
      await pumpEventQueue();
      expect(controller.selectedCar!.name, 'Mine');
      auth.emitAuthState(null);
      await pumpEventQueue();
      expect(controller.cars, isEmpty);
      expect(onPhone(), ['Mine']);
      auth.emitAuthState('u2');
      await pumpEventQueue();
      expect(controller.cars.map((car) => car.name), ['Theirs']);

      controller.dispose();
      await auth.close();
    });
  });

  test('two watchers show the same list', () async {
    await watch();
    await watch(repositories.car(uid));
    shown.clear();
    cars.addCar(newCar('Corolla'));
    await pumpEventQueue();
    expect(shown, [
      ['Corolla'],
      ['Corolla'],
    ]);
  });
}
