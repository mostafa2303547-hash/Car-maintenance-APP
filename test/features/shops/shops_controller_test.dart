import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/features/shops/controllers/shops_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_shop_repository.dart';

void main() {
  late FakeShopRepository repository;
  late List<Uri> opened;

  ShopsController create({bool openWorks = true}) => ShopsController(
    repository,
    openLink: (link) async {
      opened.add(link);
      if (!openWorks) throw Exception('no app');
      return true;
    },
  );

  setUp(() {
    opened = [];
    repository = FakeShopRepository(
      shops: const [
        Shop(id: 's2', name: 'Star Garage'),
        Shop(id: 's1', name: 'Fast Fix', mapsUrl: 'https://maps.app.goo.gl/a'),
      ],
    );
  });

  test('lists the shops sorted by name', () async {
    final controller = create();
    expect(controller.isLoading, isTrue);
    await pumpEventQueue();
    expect(controller.isLoading, isFalse);
    expect(
      [for (final s in controller.shops) s.name],
      ['Fast Fix', 'Star Garage'],
    );
  });

  test('a saved or deleted shop updates the list', () async {
    final controller = create();
    await pumpEventQueue();
    repository.addShop(const Shop(id: '', name: 'Auto Care'));
    await pumpEventQueue();
    expect(controller.shops.first.name, 'Auto Care');
    repository.deleteShop('s1');
    await pumpEventQueue();
    expect(controller.shops, hasLength(2));
  });

  test('no shops: empty list, not loading', () async {
    repository = FakeShopRepository();
    final controller = create();
    await pumpEventQueue();
    expect(controller.isLoading, isFalse);
    expect(controller.shops, isEmpty);
  });

  test('opens the Maps link', () async {
    final controller = create();
    await pumpEventQueue();
    final fastFix = controller.shops.first;
    expect(ShopsController.hasMapsLink(fastFix), isTrue);
    expect(await controller.openMaps(fastFix), isTrue);
    expect(opened, [Uri.parse('https://maps.app.goo.gl/a')]);
  });

  test('a shop without a link opens nothing', () async {
    final controller = create();
    await pumpEventQueue();
    final star = controller.shops.last;
    expect(ShopsController.hasMapsLink(star), isFalse);
    expect(await controller.openMaps(star), isFalse);
    expect(opened, isEmpty);
  });

  test('a link that cannot be opened returns false', () async {
    final controller = create(openWorks: false);
    await pumpEventQueue();
    expect(await controller.openMaps(controller.shops.first), isFalse);
  });
}
