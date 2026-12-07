import 'dart:async';

import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';

/// In-memory [CarRepository] for controller tests. Set [watchError] to make
/// [watchCars] fail.
class FakeCarRepository implements CarRepository {
  FakeCarRepository({List<Car>? cars}) : cars = [...?cars];

  final List<Car> cars;
  final Map<String, List<OdometerReading>> readings = {};
  Object? watchError;

  final _changes = StreamController<List<Car>>.broadcast();
  int _nextId = 0;

  @override
  Stream<List<Car>> watchCars() async* {
    final error = watchError;
    if (error != null) throw error;
    yield List.unmodifiable(cars);
    yield* _changes.stream;
  }

  @override
  String addCar(Car car) {
    final id = 'car-${_nextId++}';
    cars.add(car.copyWith(id: id));
    readings[id] = [
      OdometerReading(
        id: 'reading-${_nextId++}',
        value: car.currentOdometer,
        date: car.lastReadingDate,
        source: ReadingSource.manual,
      ),
    ];
    _emit();
    return id;
  }

  @override
  void updateCar(Car car) {
    final i = cars.indexWhere((c) => c.id == car.id);
    if (i < 0) return;
    cars[i] = cars[i].copyWith(name: car.name, weeklyKm: () => car.weeklyKm);
    _emit();
  }

  @override
  Future<void> deleteCar(String carId) async {
    cars.removeWhere((c) => c.id == carId);
    readings.remove(carId);
    _emit();
  }

  @override
  Stream<List<OdometerReading>> watchReadings(String carId) async* {
    final list = [...?readings[carId]]
      ..sort((a, b) => b.date.compareTo(a.date));
    yield list;
  }

  @override
  void addReading(Car car, int value, ReadingSource source) {
    if (value < car.currentOdometer) {
      throw ArgumentError.value(value, 'value');
    }
    final now = DateTime.now();
    readings
        .putIfAbsent(car.id, () => [])
        .add(
          OdometerReading(
            id: 'reading-${_nextId++}',
            value: value,
            date: now,
            source: source,
          ),
        );
    final i = cars.indexWhere((c) => c.id == car.id);
    if (i >= 0) {
      cars[i] = cars[i].copyWith(currentOdometer: value, lastReadingDate: now);
    }
    _emit();
  }

  void _emit() => _changes.add(List.unmodifiable(cars));
}
