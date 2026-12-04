import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import 'firestore_store.dart';

/// The signed-in user's document: users/{uid}.
class UserRepository {
  UserRepository(this._store);

  final FirestoreStore _store;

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
}
