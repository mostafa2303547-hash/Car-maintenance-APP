import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:car_maintenance/core/services/ocr_service.dart';
import 'package:car_maintenance/features/scan/controllers/scan_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCarRepository implements CarRepository {
  int? savedValue;
  ReadingSource? savedSource;

  @override
  void addReading(Car car, int value, ReadingSource source) {
    savedValue = value;
    savedSource = source;
  }

  @override
  String addCar(Car car) => 'new-car';

  @override
  Future<void> deleteCar(String carId) async {}

  @override
  void updateCar(Car car) {}

  @override
  Stream<List<Car>> watchCars() => const Stream.empty();

  @override
  Stream<List<OdometerReading>> watchReadings(String carId) =>
      const Stream.empty();
}

class FakeOcrService extends OcrService {
  @override
  void dispose() {}
}

void main() {
  final car = Car(
    id: 'car1',
    name: 'Test car',
    currentOdometer: 50000,
    lastReadingDate: DateTime.now(),
    weeklyKm: null,
    createdAt: DateTime.now(),
  );

  test('does not save a reading lower than the current odometer', () {
    final repository = FakeCarRepository();
    final controller = ScanController(
      car: car,
      carRepository: repository,
      ocrService: FakeOcrService(),
    );

    final result = controller.saveReading(
      value: 49999,
      source: ReadingSource.manual,
    );

    expect(result, 'lower');
    expect(repository.savedValue, isNull);
    controller.dispose();
  });

  test('returns warning until the user confirms an unusually high reading', () {
    final repository = FakeCarRepository();
    final controller = ScanController(
      car: car,
      carRepository: repository,
      ocrService: FakeOcrService(),
    );

    final firstResult = controller.saveReading(
      value: 51000,
      source: ReadingSource.camera,
    );
    expect(firstResult, 'warning');
    expect(repository.savedValue, isNull);

    final confirmedResult = controller.saveReading(
      value: 51000,
      source: ReadingSource.camera,
      allowWarning: true,
    );
    expect(confirmedResult, 'saved');
    expect(repository.savedValue, 51000);
    expect(repository.savedSource, ReadingSource.camera);
    controller.dispose();
  });
}
