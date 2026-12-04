import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import 'firestore_store.dart';

/// A car's custom categories: users/{uid}/cars/{carId}/categories.
/// The 6 built-in categories are in code (BuiltInCategories), not here.
class CategoryRepository {
  CategoryRepository(this._store);

  final FirestoreStore _store;

  /// Sorted by name.
  Stream<List<Category>> watchCategories(String carId) {
    return _store
        .categories(carId)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Category.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Returns the new category's id.
  String addCategory(String carId, String name) {
    final ref = _store.categories(carId).doc();
    _store.commit(
      _store.batch()..set(ref, Category(id: ref.id, name: name).toMap()),
    );
    return ref.id;
  }

  /// Renames the category, and the same name in every shop's worksOn (shops
  /// store custom categories by name), in one batch.
  Future<void> renameCategory(
    String carId,
    Category category,
    String newName,
  ) async {
    // Uses the phone's copy when offline.
    final shops = await _store.shops
        .where('worksOn', arrayContains: category.name)
        .get();
    final batch = _store.batch()
      ..update(_store.categories(carId).doc(category.id), {'name': newName});
    for (final shop in shops.docs) {
      final worksOn = [
        for (final item in shop.data()['worksOn'] as List<dynamic>)
          item == category.name ? newName : item,
      ];
      batch.update(shop.reference, {'worksOn': worksOn});
    }
    _store.commit(batch);
  }

  /// Deletes the category and its parts. Shops and repairs are left as they
  /// are. The confirmation dialog gets the part count from the parts the
  /// screen already shows.
  Future<void> deleteCategory(String carId, String categoryId) async {
    // Uses the phone's copy when offline.
    final parts = await _store
        .parts(carId)
        .where('category', isEqualTo: categoryId)
        .get();
    _store.deleteAll(<DocumentReference>[
      ...parts.docs.map((doc) => doc.reference),
      _store.categories(carId).doc(categoryId),
    ]);
  }
}
