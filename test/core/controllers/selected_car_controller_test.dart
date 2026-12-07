import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/models/app_user.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_car_repository.dart';
import '../../fakes/fake_user_repository.dart';

Car car(String id, {int km = 10000}) => Car(
  id: id,
  name: 'Car $id',
  currentOdometer: km,
  lastReadingDate: DateTime(2026, 12, 1),
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  late FakeAuthService auth;
  late FakeCarRepository cars;
  late FakeUserRepository users;
  late SelectedCarController controller;
  final requestedUids = <String>[];

  setUp(() {
    auth = FakeAuthService();
    cars = FakeCarRepository(cars: [car('a'), car('b')]);
    users = FakeUserRepository(
      user: const AppUser(id: 'u1', name: 'Eyad', email: 'e@x.com'),
    );
    requestedUids.clear();
    controller = SelectedCarController(auth, (uid) {
      requestedUids.add(uid);
      return cars;
    }, (uid) => users);
  });

  tearDown(() {
    controller.dispose();
    auth.close();
  });

  Future<void> signIn([String uid = 'u1']) async {
    auth.emitAuthState(uid);
    await pumpEventQueue();
  }

  test('signed out: no cars, nothing selected', () async {
    auth.emitAuthState(null);
    await pumpEventQueue();
    expect(controller.cars, isEmpty);
    expect(controller.selectedCar, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('without a saved choice it picks the first car and saves it', () async {
    await signIn();
    expect(requestedUids, ['u1']);
    expect(controller.cars.map((c) => c.id), ['a', 'b']);
    expect(controller.selectedCar?.id, 'a');
    expect(users.user!.selectedCarId, 'a');
  });

  test('restores the saved car after login', () async {
    users.user = users.user!.copyWith(selectedCarId: () => 'b');
    await signIn();
    expect(controller.selectedCar?.id, 'b');
  });

  test('select changes the car and saves it', () async {
    await signIn();
    controller.select('b');
    expect(controller.selectedCar?.id, 'b');
    expect(users.user!.selectedCarId, 'b');
  });

  test('a car that was just added is selected when it arrives', () async {
    await signIn();
    // The fake emits the new car at once; select it before the event lands.
    final id = cars.addCar(car(''));
    controller.select(id);
    expect(users.user!.selectedCarId, id);
    await pumpEventQueue();
    expect(controller.selectedCar?.id, id);
    expect(users.user!.selectedCarId, id);
  });

  test('deleting the selected car falls back to the first one', () async {
    await signIn();
    controller.select('b');
    await cars.deleteCar('b');
    await pumpEventQueue();
    expect(controller.selectedCar?.id, 'a');
    expect(users.user!.selectedCarId, 'a');
  });

  test('deleting the last car clears the choice', () async {
    cars.cars.removeLast();
    await signIn();
    await cars.deleteCar('a');
    await pumpEventQueue();
    expect(controller.selectedCar, isNull);
    expect(users.user!.selectedCarId, isNull);
  });

  test('a new car does not change the selection', () async {
    await signIn();
    cars.addCar(car(''));
    await pumpEventQueue();
    expect(controller.cars, hasLength(3));
    expect(controller.selectedCar?.id, 'a');
  });

  test('logout clears everything', () async {
    await signIn();
    auth.emitAuthState(null);
    await pumpEventQueue();
    expect(controller.uid, isNull);
    expect(controller.cars, isEmpty);
    expect(controller.selectedCar, isNull);
  });

  test('an error reading the cars is reported', () async {
    cars.watchError = StateError('offline');
    await signIn();
    expect(controller.error, isA<StateError>());
    expect(controller.isLoading, isFalse);
  });
}
