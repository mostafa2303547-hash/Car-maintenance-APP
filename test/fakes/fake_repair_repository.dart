import 'dart:async';

import 'package:car_maintenance/core/data/repair_repository.dart';
import 'package:car_maintenance/core/models/repair.dart';

/// In-memory [RepairRepository]: repairs per car id.
class FakeRepairRepository implements RepairRepository {
  final Map<String, List<Repair>> repairs = {};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  List<Repair> _sorted(String carId) =>
      [...?repairs[carId]]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<Repair>> watchRepairs(String carId) async* {
    yield _sorted(carId);
    yield* _changes.stream.map((_) => _sorted(carId));
  }

  @override
  String addRepair(String carId, Repair repair) {
    final id = 'repair-${_nextId++}';
    repairs.putIfAbsent(carId, () => []).add(repair.copyWith(id: id));
    _changes.add(null);
    return id;
  }

  @override
  void updateRepair(String carId, Repair repair) {
    final list = repairs[carId] ?? [];
    final i = list.indexWhere((r) => r.id == repair.id);
    if (i >= 0) list[i] = repair;
    _changes.add(null);
  }

  @override
  void deleteRepair(String carId, String repairId) {
    repairs[carId]?.removeWhere((r) => r.id == repairId);
    _changes.add(null);
  }
}
