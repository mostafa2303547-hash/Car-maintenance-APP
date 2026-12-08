import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/features/auth/controllers/splash_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';
import '../../../fakes/fake_car_repository.dart';

void main() {
  late FakeAuthService auth;
  late FakeCarRepository cars;
  late List<String> repositoryUids;

  final car = Car(
    id: 'c1',
    name: 'Corolla',
    currentOdometer: 52000,
    lastReadingDate: DateTime(2026, 12, 1),
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    auth = FakeAuthService();
    cars = FakeCarRepository();
    repositoryUids = [];
  });

  tearDown(() => auth.close());

  SplashController controllerWith({Duration minDelay = Duration.zero}) {
    return SplashController(auth, (uid) {
      repositoryUids.add(uid);
      return cars;
    }, minDelay: minDelay);
  }

  /// Starts [controller], then sends the first auth state like Firebase.
  Future<void> run(SplashController controller, String? uid) {
    final done = controller.start();
    auth.emitAuthState(uid);
    return done;
  }

  test('signed out goes to Login without reading cars', () async {
    final controller = controllerWith();
    await run(controller, null);
    expect(controller.route, SplashRoute.login);
    expect(repositoryUids, isEmpty);
  });

  test('signed in with no car goes to Add your first car', () async {
    final controller = controllerWith();
    await run(controller, 'u1');
    expect(controller.route, SplashRoute.addFirstCar);
    expect(repositoryUids, ['u1']);
  });

  test('signed in with a car goes to Home', () async {
    cars.cars.add(car);
    final controller = controllerWith();
    await run(controller, 'u1');
    expect(controller.route, SplashRoute.home);
  });

  test('cars that cannot be read still go to Home', () async {
    cars.watchError = StateError('offline');
    final controller = controllerWith();
    await run(controller, 'u1');
    expect(controller.route, SplashRoute.home);
  });

  test('waits at least the minimum delay', () async {
    final controller = controllerWith(
      minDelay: const Duration(milliseconds: 200),
    );
    var notified = 0;
    controller.addListener(() => notified++);
    final stopwatch = Stopwatch()..start();

    final done = run(controller, null);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.route, isNull);
    expect(notified, 0);

    await done;
    expect(
      stopwatch.elapsed,
      greaterThanOrEqualTo(const Duration(milliseconds: 200)),
    );
    expect(controller.route, SplashRoute.login);
    expect(notified, 1);
  });

  test('an auth stream that ends without a state goes to Login', () async {
    final controller = controllerWith();
    final done = controller.start();
    await auth.close();
    await done;
    expect(controller.route, SplashRoute.login);
  });

  test('start runs only once', () async {
    final controller = controllerWith();
    final first = controller.start();
    final second = controller.start();
    auth.emitAuthState(null);
    await Future.wait([first, second]);
    expect(controller.route, SplashRoute.login);
  });

  test('does not notify after dispose', () async {
    final controller = controllerWith(
      minDelay: const Duration(milliseconds: 20),
    );
    final done = run(controller, null);
    controller.dispose();
    await done;
    expect(controller.route, isNull);
  });

  test('signed in with an unverified email goes to Verify email', () async {
    await auth.signUp(email: 'new@b.com', password: 'blue tiger river');
    final controller = controllerWith();
    await run(controller, FakeAuthService.uidFor('new@b.com'));
    expect(controller.route, SplashRoute.verifyEmail);
    expect(repositoryUids, isEmpty);
  });
}
