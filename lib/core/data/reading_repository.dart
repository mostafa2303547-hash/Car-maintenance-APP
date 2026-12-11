import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car.dart';
import '../models/odometer_reading.dart';
import 'firestore_store.dart';

/// A car's odometer readings: users/{uid}/cars/{carId}/readings. Saving a
/// reading also updates the car's currentOdometer and lastReadingDate, in
/// the same batch.
class ReadingRepository {
  ReadingRepository(this._store);

  final FirestoreStore _store;

  /// Newest first.
  Stream<List<OdometerReading>> watchReadings(String carId) {
    return _store
        .readings(carId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              OdometerReading.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Saves a reading (scan or manual entry) and makes it the car's current
  /// odometer, in one batch. Throws [ArgumentError] if [value] is lower than
  /// the car's current odometer. The "unusually high" warning is the
  /// controller's job.
  void addReading(Car car, int value, ReadingSource source) {
    if (value < car.currentOdometer) {
      throw ArgumentError.value(
        value,
        'value',
        'Lower than the current odometer (${car.currentOdometer} km)',
      );
    }
    final batch = _store.batch();
    addToBatch(batch, car.id, value, source, DateTime.now());
    _store.commit(batch);
  }

  /// Adds a reading and the car's odometer update to [batch]. Used by
  /// [addReading] and by `CarRepository.addCar` (the first reading).
  void addToBatch(
    WriteBatch batch,
    String carId,
    int value,
    ReadingSource source,
    DateTime date,
  ) {
    final reading = OdometerReading(
      id: '',
      value: value,
      date: date,
      source: source,
    );
    batch
      ..set(_store.readings(carId).doc(), reading.toMap())
      ..update(_store.cars.doc(carId), {
        'currentOdometer': value,
        'lastReadingDate': date,
      });
  }
}
