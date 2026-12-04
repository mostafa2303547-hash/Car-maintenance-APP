import '../models/repair.dart';
import 'firestore_store.dart';

/// A car's repairs: users/{uid}/cars/{carId}/repairs. Saving a repair never
/// changes a part or the car's odometer.
class RepairRepository {
  RepairRepository(this._store);

  final FirestoreStore _store;

  /// Newest first.
  Stream<List<Repair>> watchRepairs(String carId) {
    return _store
        .repairs(carId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Repair.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Returns the new repair's id.
  String addRepair(String carId, Repair repair) {
    final ref = _store.repairs(carId).doc();
    _store.commit(_store.batch()..set(ref, repair.toMap()));
    return ref.id;
  }

  void updateRepair(String carId, Repair repair) {
    _store.commit(
      _store.batch()..set(_store.repairs(carId).doc(repair.id), repair.toMap()),
    );
  }

  void deleteRepair(String carId, String repairId) {
    _store.commit(_store.batch()..delete(_store.repairs(carId).doc(repairId)));
  }
}
