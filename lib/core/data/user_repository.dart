import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import 'car_local_store.dart';
import 'firestore_store.dart';

/// The signed-in user's document: users/{uid}.
class UserRepository {
  UserRepository(this._store, this._localCars);

  final FirestoreStore _store;
  final CarLocalStore _localCars;

  /// Emits null until the user document exists.
  Stream<AppUser?> watchUser() {
    return _store.userDoc.snapshots().map(
      (doc) =>
          doc.exists ? AppUser.fromMap(doc.id, FirestoreStore.read(doc)) : null,
    );
  }

  void saveUser(AppUser user) {
    _store.commit(
      _store.batch()
        ..set(_store.userDoc, user.toMap(), SetOptions(merge: true)),
    );
  }

  /// The car every screen shows. Null when the user has no car.
  void setSelectedCar(String? carId) {
    _store.commit(
      _store.batch()..set(_store.userDoc, {
        'selectedCarId': carId,
      }, SetOptions(merge: true)),
    );
  }

  /// Deletes everything the user has in Firestore: every car with its
  /// parts, readings, repairs and custom categories, every shop, and
  /// users/{uid} itself. Unlike other writes it waits for the server, so it
  /// fails without internet (the login must only be deleted after the data,
  /// while the security rules still let the user in). Then clears the cars
  /// saved on the phone.
  Future<void> deleteAccountData() async {
    final refs = <DocumentReference>[];
    final cars = await _store.cars.get(const GetOptions(source: Source.server));
    for (final car in cars.docs) {
      for (final collection in [
        _store.parts(car.id),
        _store.readings(car.id),
        _store.repairs(car.id),
        _store.categories(car.id),
      ]) {
        final snapshot = await collection.get(
          const GetOptions(source: Source.server),
        );
        refs.addAll(snapshot.docs.map((doc) => doc.reference));
      }
      refs.add(car.reference);
    }
    final shops = await _store.shops.get(
      const GetOptions(source: Source.server),
    );
    refs.addAll(shops.docs.map((doc) => doc.reference));
    refs.add(_store.userDoc);
    for (var i = 0; i < refs.length; i += 500) {
      final batch = _store.batch();
      for (final ref in refs.skip(i).take(500)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
    _localCars.clear(_store.uid);
  }
}
