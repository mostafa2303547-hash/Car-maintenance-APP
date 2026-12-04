import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

/// The paths and helpers every repository shares. Everything lives under
/// users/{uid}, the only place the security rules allow.
///
/// Writes do not wait for the server. Firestore saves them on the phone
/// first, so saving works without internet and syncs when the connection
/// comes back. Streams update right away from the phone's copy.
class FirestoreStore {
  FirestoreStore({required this.firestore, required this.uid});

  final FirebaseFirestore firestore;

  /// The signed-in user's Firebase Auth uid.
  final String uid;

  DocumentReference<Map<String, dynamic>> get userDoc =>
      firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> get cars =>
      userDoc.collection('cars');

  CollectionReference<Map<String, dynamic>> get shops =>
      userDoc.collection('shops');

  CollectionReference<Map<String, dynamic>> categories(String carId) =>
      cars.doc(carId).collection('categories');

  CollectionReference<Map<String, dynamic>> parts(String carId) =>
      cars.doc(carId).collection('parts');

  CollectionReference<Map<String, dynamic>> readings(String carId) =>
      cars.doc(carId).collection('readings');

  CollectionReference<Map<String, dynamic>> repairs(String carId) =>
      cars.doc(carId).collection('repairs');

  WriteBatch batch() => firestore.batch();

  /// Commits without waiting for the server. Offline, `commit()` only
  /// finishes once the phone is back online, so awaiting it would leave
  /// "Save" spinning.
  void commit(WriteBatch batch) {
    unawaited(
      batch.commit().catchError((Object error, StackTrace stackTrace) {
        log(
          'Firestore write failed',
          name: 'FirestoreStore',
          error: error,
          stackTrace: stackTrace,
        );
      }),
    );
  }

  /// Deletes [refs], 500 per batch (the most one batch holds).
  void deleteAll(List<DocumentReference> refs) {
    for (var i = 0; i < refs.length; i += 500) {
      final batch = firestore.batch();
      for (final ref in refs.skip(i).take(500)) {
        batch.delete(ref);
      }
      commit(batch);
    }
  }

  /// A document's data with Firestore [Timestamp]s turned into the
  /// [DateTime]s the models use.
  static Map<String, dynamic> read(DocumentSnapshot<Map<String, dynamic>> doc) {
    return (doc.data() ?? const <String, dynamic>{}).map(
      (key, value) =>
          MapEntry(key, value is Timestamp ? value.toDate() : value),
    );
  }
}
