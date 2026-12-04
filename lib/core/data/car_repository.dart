import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car.dart';
import '../models/odometer_reading.dart';
import 'firestore_store.dart';

/// Cars and their odometer readings: users/{uid}/cars/{carId} and
/// .../readings. A reading always updates its car in the same batch, so the
/// two live together.
class CarRepository {
  CarRepository(this._store);

  final FirestoreStore _store;

  Stream<List<Car>> watchCars() {
    return _store.cars
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Car.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Saves a new car and its odometer as the first reading (manual). Adds no
  /// parts: every category starts empty. Returns the new car's id.
  String addCar(Car car) {
    final ref = _store.cars.doc();
    final batch = _store.batch()..set(ref, car.toMap());
    _addReadingTo(
      batch,
      ref.id,
      car.currentOdometer,
      ReadingSource.manual,
      car.lastReadingDate,
    );
    _store.commit(batch);
    return ref.id;
  }

  /// Updates the car's name and weekly km. Editing a car never changes the
  /// odometer: only [addReading] does.
  void updateCar(Car car) {
    _store.commit(
      _store.batch()..update(_store.cars.doc(car.id), {
        'name': car.name,
        'weeklyKm': car.weeklyKm,
      }),
    );
  }

  /// Deletes the car with its parts, readings, repairs and custom
  /// categories. Firestore does not delete sub-collections on its own.
  Future<void> deleteCar(String carId) async {
    final refs = <DocumentReference>[];
    for (final collection in [
      _store.parts(carId),
      _store.readings(carId),
      _store.repairs(carId),
      _store.categories(carId),
    ]) {
      // Uses the phone's copy when offline.
      final snapshot = await collection.get();
      refs.addAll(snapshot.docs.map((doc) => doc.reference));
    }
    refs.add(_store.cars.doc(carId));
    _store.deleteAll(refs);
  }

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
    _addReadingTo(batch, car.id, value, source, DateTime.now());
    _store.commit(batch);
  }

  void _addReadingTo(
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
