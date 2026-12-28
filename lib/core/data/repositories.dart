import 'package:cloud_firestore/cloud_firestore.dart';

import 'car_local_store.dart';
import 'car_repository.dart';
import 'category_repository.dart';
import 'firestore_store.dart';
import 'part_repository.dart';
import 'reading_repository.dart';
import 'repair_repository.dart';
import 'shop_repository.dart';
import 'user_repository.dart';

/// Builds a signed-in user's repositories. Provided in main.dart, so
/// controllers that only learn the uid at run time (sign up, splash) can
/// take `repositories.user` or `repositories.car` as a factory.
class Repositories {
  Repositories(this._firestore, this._localCars);

  final FirebaseFirestore _firestore;

  /// The cars saved on the phone, shared by every repository.
  final CarLocalStore _localCars;

  FirestoreStore _store(String uid) =>
      FirestoreStore(firestore: _firestore, uid: uid);

  UserRepository user(String uid) => UserRepository(_store(uid), _localCars);
  CarRepository car(String uid) => CarRepository(_store(uid), _localCars);
  ReadingRepository reading(String uid) =>
      ReadingRepository(_store(uid), _localCars);
  CategoryRepository category(String uid) => CategoryRepository(_store(uid));
  PartRepository part(String uid) => PartRepository(_store(uid));
  RepairRepository repair(String uid) => RepairRepository(_store(uid));
  ShopRepository shop(String uid) => ShopRepository(_store(uid));
}
