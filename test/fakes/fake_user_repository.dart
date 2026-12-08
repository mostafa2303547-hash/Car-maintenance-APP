import 'dart:async';

import 'package:car_maintenance/core/data/user_repository.dart';
import 'package:car_maintenance/core/models/app_user.dart';

/// In-memory [UserRepository] for controller tests. [savedUsers] keeps every
/// user passed to [saveUser], in order; [user] is the stored document.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.user});

  AppUser? user;
  final List<AppUser> savedUsers = [];
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> watchUser() async* {
    yield user;
    yield* _changes.stream;
  }

  @override
  void saveUser(AppUser newUser) {
    savedUsers.add(newUser);
    user = newUser;
    _changes.add(newUser);
  }

  /// Set to make [deleteAccountData] fail, as it does offline.
  Object? deleteError;
  bool deletedAccountData = false;

  @override
  Future<void> deleteAccountData() async {
    final error = deleteError;
    if (error != null) throw error;
    deletedAccountData = true;
    user = null;
    _changes.add(null);
  }

  @override
  void setSelectedCar(String? carId) {
    final current = user;
    if (current == null) return;
    user = current.copyWith(selectedCarId: () => carId);
    _changes.add(user);
  }
}
