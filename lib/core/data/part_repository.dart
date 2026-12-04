import '../models/car.dart';
import '../models/part.dart';
import 'firestore_store.dart';

/// A car's parts: users/{uid}/cars/{carId}/parts. The user adds every part;
/// the app never creates one.
class PartRepository {
  PartRepository(this._store);

  final FirestoreStore _store;

  /// Sorted by name. Screens sort by urgency with ReminderCalculator.
  Stream<List<Part>> watchParts(String carId) {
    return _store
        .parts(carId)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Part.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Returns the new part's id. The part form has already checked the
  /// values (CLAUDE.md, "Categories, parts and shops").
  String addPart(String carId, Part part) {
    final ref = _store.parts(carId).doc();
    _store.commit(_store.batch()..set(ref, part.toMap()));
    return ref.id;
  }

  void updatePart(String carId, Part part) {
    _store.commit(
      _store.batch()..set(_store.parts(carId).doc(part.id), part.toMap()),
    );
  }

  void deletePart(String carId, String partId) {
    _store.commit(_store.batch()..delete(_store.parts(carId).doc(partId)));
  }

  /// "Mark as changed": the last change becomes the car's current odometer
  /// and today. Creates no repair and no reading.
  void markPartChanged(Car car, Part part) {
    _store.commit(
      _store.batch()..update(_store.parts(car.id).doc(part.id), {
        'lastChangeOdometer': car.currentOdometer,
        'lastChangeDate': DateTime.now(),
      }),
    );
  }
}
