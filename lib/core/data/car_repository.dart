import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car.dart';
import '../models/odometer_reading.dart';
import 'firestore_store.dart';
import 'reading_repository.dart';

/// The user's cars: users/{uid}/cars/{carId}. Readings have their own
/// [ReadingRepository].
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

  /// Saves a new car and its odometer as the first reading (manual), in one
  /// batch. Adds no parts: every category starts empty. Returns the new
  /// car's id.
  String addCar(Car car) {
    final ref = _store.cars.doc();
    final batch = _store.batch()..set(ref, car.toMap());
    ReadingRepository(_store).addToBatch(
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
  /// odometer: only `ReadingRepository.addReading` does.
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
}
