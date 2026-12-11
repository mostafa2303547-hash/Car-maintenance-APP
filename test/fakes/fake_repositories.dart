import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/data/category_repository.dart';
import 'package:car_maintenance/core/data/part_repository.dart';
import 'package:car_maintenance/core/data/reading_repository.dart';
import 'package:car_maintenance/core/data/repair_repository.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/data/shop_repository.dart';
import 'package:car_maintenance/core/data/user_repository.dart';

import '../features/maintenance/fakes/in_memory_maintenance_data.dart';
import 'fake_car_repository.dart';
import 'fake_reading_repository.dart';
import 'fake_repair_repository.dart';
import 'fake_shop_repository.dart';
import 'fake_user_repository.dart';

/// [Repositories] that hand out the in-memory fakes, the same ones for any
/// uid. [maintenance] holds the parts and custom categories (of any car).
class FakeRepositories implements Repositories {
  FakeRepositories({InMemoryMaintenanceData? maintenance})
    : maintenance = maintenance ?? InMemoryMaintenanceData();

  final InMemoryMaintenanceData maintenance;
  final users = FakeUserRepository();
  final cars = FakeCarRepository();
  late final readings = FakeReadingRepository(cars);
  final repairs = FakeRepairRepository();
  final shops = FakeShopRepository();

  @override
  UserRepository user(String uid) => users;

  @override
  CarRepository car(String uid) => cars;

  @override
  ReadingRepository reading(String uid) => readings;

  @override
  CategoryRepository category(String uid) => maintenance;

  @override
  PartRepository part(String uid) => maintenance;

  @override
  RepairRepository repair(String uid) => repairs;

  @override
  ShopRepository shop(String uid) => shops;
}
