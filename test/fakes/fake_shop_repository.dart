import 'dart:async';

import 'package:car_maintenance/core/data/shop_repository.dart';
import 'package:car_maintenance/core/models/shop.dart';

/// In-memory [ShopRepository]: the user's shops, sorted by name.
class FakeShopRepository implements ShopRepository {
  FakeShopRepository({List<Shop>? shops}) : shops = [...?shops];

  final List<Shop> shops;
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  List<Shop> _sorted() => [...shops]..sort((a, b) => a.name.compareTo(b.name));

  @override
  Stream<List<Shop>> watchShops() async* {
    yield _sorted();
    yield* _changes.stream.map((_) => _sorted());
  }

  @override
  String addShop(Shop shop) {
    final id = 'shop-${_nextId++}';
    shops.add(shop.copyWith(id: id));
    _changes.add(null);
    return id;
  }

  @override
  void updateShop(Shop shop) {
    final i = shops.indexWhere((s) => s.id == shop.id);
    if (i >= 0) shops[i] = shop;
    _changes.add(null);
  }

  /// Deletes only the shop, like the real one: repairs keep its id.
  @override
  void deleteShop(String shopId) {
    shops.removeWhere((s) => s.id == shopId);
    _changes.add(null);
  }
}
