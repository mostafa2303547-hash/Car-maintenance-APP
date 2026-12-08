import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/car_repository.dart';
import '../../../core/data/firestore_store.dart';
import '../../../core/models/car.dart';
import '../../../core/models/odometer_reading.dart';

/// Temporary in-memory repository for the odometer UI test screen.
/// It deliberately does not write anything to Firebase.
class TestCarRepository extends CarRepository {
  TestCarRepository()
      : super(
          FirestoreStore(
            firestore: FirebaseFirestore.instance,
            uid: 'temporary-odometer-ui-test',
          ),
        );

  int currentOdometer = 120000;
  DateTime lastReadingDate = DateTime.now().subtract(const Duration(days: 7));
  final List<OdometerReading> readings = [];

  Car get testCar => Car(
        id: 'temporary-test-car',
        name: 'Toyota Corolla (Test Car)',
        currentOdometer: currentOdometer,
        lastReadingDate: lastReadingDate,
        weeklyKm: 250,
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
      );

  @override
  void addReading(Car car, int value, ReadingSource source) {
    if (value < currentOdometer) {
      throw ArgumentError.value(value, 'value', 'Reading is lower than current odometer');
    }

    final now = DateTime.now();
    currentOdometer = value;
    lastReadingDate = now;
    readings.insert(
      0,
      OdometerReading(
        id: 'test-${readings.length + 1}',
        value: value,
        date: now,
        source: source,
      ),
    );
  }

  void reset() {
    currentOdometer = 120000;
    lastReadingDate = DateTime.now().subtract(const Duration(days: 7));
    readings.clear();
  }
}
