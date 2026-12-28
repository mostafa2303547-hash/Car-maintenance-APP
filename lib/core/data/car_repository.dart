import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car.dart';
import '../models/odometer_reading.dart';
import 'car_local_store.dart';
import 'firestore_store.dart';
import 'reading_repository.dart';

/// The user's cars, saved on the phone ([CarLocalStore], shared_preferences)
/// and in Firestore (users/{uid}/cars/{carId}).
///
/// - Reading: always from the phone.
/// - Changing a car: on the phone first, then in Firestore, which queues the
///   change while offline and uploads it when the internet is back.
/// - Changes from the server are copied to the phone ([watchCars]).
///
/// Readings have their own [ReadingRepository].
class CarRepository {
  CarRepository(this._store, this._local);

  final FirestoreStore _store;
  final CarLocalStore _local;

  String get _uid => _store.uid;

  /// The cars on the phone, oldest first, and again after every change. With
  /// none on the phone (a first login) it waits for Firestore's answer, so
  /// "no cars" is never shown before it is known.
  ///
  /// Meanwhile it copies the server's cars to the phone. Firestore's own
  /// cached copy can be empty or old, so it is only used to fill a phone
  /// that has no saved list yet.
  Stream<List<Car>> watchCars() {
    late final StreamController<List<Car>> controller;
    StreamSubscription<void>? phone;
    StreamSubscription<Object>? cloud;
    var hasEmitted = false;

    void emit() {
      hasEmitted = true;
      controller.add(_local.readAll(_uid));
    }

    controller = StreamController<List<Car>>(
      onListen: () {
        phone = _local.changes(_uid).listen((_) => emit());
        if (_local.readAll(_uid).isNotEmpty) emit();
        cloud = _watchFirestore().listen((answer) {
          final copy = !answer.isFromCache || !_local.hasList(_uid);
          final changed = copy && _local.replaceAll(_uid, answer.cars);
          // A change is emitted by the phone's listener above.
          if (!changed && !hasEmitted) emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await phone?.cancel();
        await cloud?.cancel();
      },
    );
    return controller.stream;
  }

  /// Firestore's cars, with this phone's waiting changes already in them.
  /// Metadata changes are included so the server's answer always arrives,
  /// also when it equals the cached copy.
  Stream<({List<Car> cars, bool isFromCache})> _watchFirestore() {
    return _store.cars
        .orderBy('createdAt')
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => (
            cars: [
              for (final doc in snapshot.docs)
                Car.fromMap(doc.id, FirestoreStore.read(doc)),
            ],
            isFromCache: snapshot.metadata.isFromCache,
          ),
        );
  }

  /// Saves a new car and its odometer as the first reading (manual), in one
  /// batch. Adds no parts: every category starts empty. Returns the new
  /// car's id.
  String addCar(Car car) {
    final ref = _store.cars.doc();
    _local.create(_uid, car.copyWith(id: ref.id));
    final batch = _store.batch()..set(ref, car.toMap());
    ReadingRepository(_store, _local).addToBatch(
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
    final saved = _local.read(_uid, car.id);
    if (saved != null) {
      _local.update(
        _uid,
        saved.copyWith(name: car.name, weeklyKm: () => car.weeklyKm),
      );
    }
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
    _local.delete(_uid, carId);
    _store.deleteAll(refs);
  }
}
