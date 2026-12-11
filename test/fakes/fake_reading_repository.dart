import 'dart:async';

import 'package:car_maintenance/core/data/reading_repository.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'fake_car_repository.dart';

/// In-memory [ReadingRepository]. Readings are stored in [cars], so saving
/// one also moves that car's odometer, like the real single batch.
class FakeReadingRepository implements ReadingRepository {
  FakeReadingRepository(this.cars);

  final FakeCarRepository cars;
  final _changes = StreamController<void>.broadcast();

  List<OdometerReading> _sorted(String carId) =>
      [...?cars.readings[carId]]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<OdometerReading>> watchReadings(String carId) async* {
    yield _sorted(carId);
    yield* _changes.stream.map((_) => _sorted(carId));
  }

  @override
  void addReading(Car car, int value, ReadingSource source) {
    if (value < car.currentOdometer) {
      throw ArgumentError.value(value, 'value');
    }
    cars.storeReading(car.id, value, source, DateTime.now());
    _changes.add(null);
  }

  /// Only the real repositories share a Firestore batch.
  @override
  void addToBatch(
    WriteBatch batch,
    String carId,
    int value,
    ReadingSource source,
    DateTime date,
  ) => throw UnimplementedError();
}
