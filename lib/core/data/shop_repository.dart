import '../models/shop.dart';
import 'firestore_store.dart';

/// The user's workshops: users/{uid}/shops (shared by all their cars).
class ShopRepository {
  ShopRepository(this._store);

  final FirestoreStore _store;

  /// Sorted by name.
  Stream<List<Shop>> watchShops() {
    return _store.shops
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              Shop.fromMap(doc.id, FirestoreStore.read(doc)),
          ],
        );
  }

  /// Returns the new shop's id.
  String addShop(Shop shop) {
    final ref = _store.shops.doc();
    _store.commit(_store.batch()..set(ref, shop.toMap()));
    return ref.id;
  }

  void updateShop(Shop shop) {
    _store.commit(_store.batch()..set(_store.shops.doc(shop.id), shop.toMap()));
  }

  /// Deletes only the shop. Repairs keep its id and show no shop name.
  void deleteShop(String shopId) {
    _store.commit(_store.batch()..delete(_store.shops.doc(shopId)));
  }
}
