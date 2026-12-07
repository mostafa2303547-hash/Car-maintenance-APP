import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/data/repair_repository.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/data/user_repository.dart';

import 'fake_car_repository.dart';
import 'fake_repair_repository.dart';
import 'fake_user_repository.dart';

/// [Repositories] that hand out the in-memory fakes, the same ones for any
/// uid.
class FakeRepositories implements Repositories {
  final users = FakeUserRepository();
  final cars = FakeCarRepository();
  final repairs = FakeRepairRepository();

  @override
  UserRepository user(String uid) => users;

  @override
  CarRepository car(String uid) => cars;

  @override
  RepairRepository repair(String uid) => repairs;
}
