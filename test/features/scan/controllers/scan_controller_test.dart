import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:car_maintenance/features/cars/car_form_validator.dart';
import 'package:car_maintenance/features/scan/controllers/odometer_scanner.dart';
import 'package:car_maintenance/features/scan/controllers/scan_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_car_repository.dart';
import '../../../fakes/fake_odometer_scanner.dart';

void main() {
  final today = DateTime(2026, 12, 8, 10);
  final car = Car(
    id: 'car1',
    name: 'Test car',
    currentOdometer: 50000,
    lastReadingDate: today,
    weeklyKm: null,
    createdAt: DateTime(2026, 1, 1),
  );

  late FakeCarRepository cars;
  late FakeOdometerScanner scanner;
  late ScanController controller;

  setUp(() {
    cars = FakeCarRepository(cars: [car]);
    scanner = FakeOdometerScanner(number: '50300');
    controller = ScanController(
      car: car,
      carRepository: cars,
      scanner: scanner,
      clock: () => today,
    );
  });

  OdometerReading? lastReading() {
    final list = cars.readings['car1'];
    return list == null || list.isEmpty ? null : list.last;
  }

  group('save', () {
    test('does not save a reading lower than the current odometer', () {
      final result = controller.save('49,999');

      expect(result, ReadingSaveResult.invalid);
      expect(controller.readingError, readingErrorLower);
      expect(lastReading(), isNull);
    });

    test('needs confirming an unusually high reading, then saves it', () {
      controller.startManualEntry();

      expect(controller.save('51000'), ReadingSaveResult.needsConfirm);
      expect(lastReading(), isNull);

      expect(
        controller.save('51000', confirmed: true),
        ReadingSaveResult.saved,
      );
      expect(lastReading()!.value, 51000);
      expect(lastReading()!.source, ReadingSource.manual);
      expect(cars.cars.single.currentOdometer, 51000);
    });

    test('saves a plausible reading straight away', () {
      expect(controller.save('50,400'), ReadingSaveResult.saved);
      expect(lastReading()!.value, 50400);
      expect(controller.readingError, isNull);
    });

    test('reads Arabic digits and thousands separators', () {
      expect(controller.save('٥٠٬٤٠٠'), ReadingSaveResult.saved);
      expect(lastReading()!.value, 50400);
    });

    test('refuses an empty field, words and a too-large number', () {
      expect(controller.save(''), ReadingSaveResult.invalid);
      expect(controller.readingError, carErrorRequired);
      expect(controller.save('12a'), ReadingSaveResult.invalid);
      expect(controller.readingError, carErrorWholeNumber);
      expect(controller.save('1000000'), ReadingSaveResult.invalid);
      expect(controller.readingError, carErrorOdometerRange);
      expect(lastReading(), isNull);
    });

    test('the same reading as now is allowed', () {
      expect(controller.save('50000'), ReadingSaveResult.saved);
    });

    test('a photo reading is saved as camera', () async {
      expect(await controller.takePhoto(), isTrue);
      expect(controller.save('50300'), ReadingSaveResult.saved);
      expect(lastReading()!.source, ReadingSource.camera);
    });
  });

  group('photos', () {
    test('takes a photo after the camera is allowed and reads it', () async {
      final ready = await controller.takePhoto();

      expect(ready, isTrue);
      expect(scanner.cameraRequests, 1);
      expect(scanner.picks, [true]);
      expect(controller.photoPath, '/fake/odometer.jpg');
      expect(controller.detectedNumber, '50300');
      expect(controller.issue, isNull);
      expect(controller.isBusy, isFalse);
    });

    test('camera refused: stays, and says so', () async {
      scanner.access = CameraAccess.denied;

      expect(await controller.takePhoto(), isFalse);
      expect(controller.issue, ScanIssue.cameraDenied);
      expect(scanner.picks, isEmpty);
    });

    test('camera blocked: offers the phone settings', () async {
      scanner.access = CameraAccess.blocked;

      expect(await controller.takePhoto(), isFalse);
      expect(controller.issue, ScanIssue.cameraBlocked);
      await controller.openSettings();
      expect(scanner.settingsOpened, 1);
    });

    test('no number found still goes on to the confirm screen', () async {
      scanner.number = null;

      expect(await controller.pickFromGallery(), isTrue);
      expect(scanner.picks, [false]);
      expect(controller.issue, ScanIssue.noNumber);
      expect(controller.detectedNumber, isNull);
    });

    test('cancelling the picker changes nothing', () async {
      scanner.photoPath = null;

      expect(await controller.pickFromGallery(), isFalse);
      expect(controller.issue, isNull);
      expect(controller.photoPath, isNull);
    });

    test('a failing camera is reported, never thrown', () async {
      scanner.fail = true;

      expect(await controller.takePhoto(), isFalse);
      expect(controller.issue, ScanIssue.failed);
      expect(controller.isBusy, isFalse);
    });

    test('manual entry forgets the last photo', () async {
      await controller.takePhoto();
      controller.startManualEntry();

      expect(controller.photoPath, isNull);
      expect(controller.detectedNumber, isNull);
    });
  });

  test('checkReading flags a lower reading when the field is left', () {
    controller.checkReading('40000');
    expect(controller.readingError, readingErrorLower);
    controller.checkReading('60000');
    expect(controller.readingError, isNull);
  });

  test('closing the screen closes the reader', () {
    controller.dispose();
    expect(scanner.disposed, isTrue);
  });
}
