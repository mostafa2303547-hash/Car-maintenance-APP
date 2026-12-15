import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/features/shops/controllers/shop_form_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_car_repository.dart';
import '../../fakes/fake_repair_repository.dart';
import '../../fakes/fake_shop_repository.dart';
import '../maintenance/fakes/in_memory_maintenance_data.dart';

/// Custom categories whose stream always fails.
class _FailingCategories extends InMemoryMaintenanceData {
  @override
  Stream<List<Category>> watchCategories(String carId) =>
      Stream.error(Exception('offline'));
}

Car _car(String id) => Car(
  id: id,
  name: 'Car $id',
  currentOdometer: 52000,
  lastReadingDate: DateTime(2026, 6, 1),
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  late FakeShopRepository shops;
  late FakeCarRepository cars;
  late InMemoryMaintenanceData categories;

  ShopFormController create({Shop? shop}) => ShopFormController(
    shops: shops,
    cars: cars,
    categories: categories,
    shop: shop,
  );

  setUp(() {
    shops = FakeShopRepository();
    cars = FakeCarRepository(cars: [_car('a'), _car('b')]);
    categories = InMemoryMaintenanceData()
      ..addCategory('a', 'Gearbox')
      ..addCategory('b', 'Battery')
      // The same name on two cars is one tick box.
      ..addCategory('b', 'Gearbox');
  });

  group('categories to tick', () {
    test(
      'loads the built-in categories and every car\'s custom ones',
      () async {
        final controller = create();
        expect(controller.isLoading, isTrue);
        await pumpEventQueue();

        expect(controller.isLoading, isFalse);
        expect(controller.hasError, isFalse);
        expect(controller.customCategoryNames, ['Battery', 'Gearbox']);
        expect(controller.worksOnOptions, [
          ...BuiltInCategories.all,
          'Battery',
          'Gearbox',
        ]);
      },
    );

    test('a car added later brings its custom categories', () async {
      final controller = create();
      await pumpEventQueue();
      final id = cars.addCar(_car('c'));
      categories.addCategory(id, 'Turbo');
      await pumpEventQueue();

      expect(controller.customCategoryNames, ['Battery', 'Gearbox', 'Turbo']);
    });

    test('a failed load shows an error but the form still saves', () async {
      categories = _FailingCategories();
      final controller = create()..updateName('Fast Fix');
      await pumpEventQueue();

      expect(controller.hasError, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.worksOnOptions, BuiltInCategories.all);
      expect(controller.save(), isTrue);
      expect(shops.shops.single.name, 'Fast Fix');
    });

    test('toggling ticks and unticks an option', () async {
      final controller = create();
      await pumpEventQueue();
      controller.toggleWorksOn(BuiltInCategories.tyres);
      expect(controller.isWorksOn(BuiltInCategories.tyres), isTrue);
      controller.toggleWorksOn(BuiltInCategories.tyres);
      expect(controller.isWorksOn(BuiltInCategories.tyres), isFalse);
    });
  });

  group('validation', () {
    test('no errors show before the first save', () {
      final controller = create();
      expect(controller.nameError, isNull);
      expect(controller.mapsUrlError, isNull);
    });

    test('an empty name is refused', () async {
      final controller = create()..updateName('   ');
      await pumpEventQueue();

      expect(controller.save(), isFalse);
      expect(controller.nameError, ShopFormError.nameEmpty);
      expect(shops.shops, isEmpty);
    });

    test('an invalid Maps link is refused', () async {
      final controller = create()
        ..updateName('Fast Fix')
        ..updateMapsUrl('not a link');

      expect(controller.save(), isFalse);
      expect(controller.mapsUrlError, ShopFormError.mapsUrlInvalid);
      expect(controller.nameError, isNull);
      expect(shops.shops, isEmpty);

      // The error follows the value after the first save.
      controller.updateMapsUrl('https://maps.app.goo.gl/abc123');
      expect(controller.mapsUrlError, isNull);
    });

    test('isValidLink accepts only full web links', () {
      expect(
        ShopFormController.isValidLink('https://maps.app.goo.gl/x1'),
        isTrue,
      );
      expect(
        ShopFormController.isValidLink(
          'https://www.google.com/maps/place/Cairo',
        ),
        isTrue,
      );
      expect(ShopFormController.isValidLink('http://goo.gl/maps/x'), isTrue);
      expect(ShopFormController.isValidLink('maps.app.goo.gl/x1'), isFalse);
      expect(ShopFormController.isValidLink('https://localhost'), isFalse);
      expect(ShopFormController.isValidLink('ftp://maps.google.com'), isFalse);
      expect(ShopFormController.isValidLink('https://a b.com'), isFalse);
      expect(ShopFormController.isValidLink(''), isFalse);
    });
  });

  group('saving', () {
    test(
      'adds a shop with the trimmed name, link and ticked categories',
      () async {
        final controller = create();
        await pumpEventQueue();
        controller
          ..updateName('  Fast Fix  ')
          ..updateMapsUrl(' https://maps.app.goo.gl/abc ')
          ..toggleWorksOn('Gearbox')
          ..toggleWorksOn(BuiltInCategories.brakes);

        expect(controller.save(), isTrue);
        final saved = shops.shops.single;
        expect(saved.name, 'Fast Fix');
        expect(saved.mapsUrl, 'https://maps.app.goo.gl/abc');
        // In the order the tick boxes show, not the order they were ticked.
        expect(saved.worksOn, [BuiltInCategories.brakes, 'Gearbox']);
      },
    );

    test('an empty link is saved as no link', () {
      final controller = create()..updateName('Fast Fix');
      expect(controller.save(), isTrue);
      expect(shops.shops.single.mapsUrl, isNull);
    });

    test('a second save does nothing', () {
      final controller = create()..updateName('Fast Fix');
      expect(controller.save(), isTrue);
      expect(controller.save(), isFalse);
      expect(shops.shops, hasLength(1));
    });
  });

  group('editing', () {
    const existing = Shop(
      id: 'shop-1',
      name: 'Old name',
      mapsUrl: 'https://maps.app.goo.gl/old',
      // 'Turbo' was a custom category that has since been deleted.
      worksOn: [BuiltInCategories.tyres, 'Turbo'],
    );

    setUp(() => shops = FakeShopRepository(shops: [existing]));

    test('starts with the shop\'s values', () async {
      final controller = create(shop: existing);
      await pumpEventQueue();

      expect(controller.isEditing, isTrue);
      expect(controller.name, 'Old name');
      expect(controller.mapsUrl, 'https://maps.app.goo.gl/old');
      expect(controller.isWorksOn(BuiltInCategories.tyres), isTrue);
      // A value that is no longer a category stays visible, so it can be
      // unticked, and is not dropped silently.
      expect(controller.worksOnOptions.last, 'Turbo');
      expect(controller.isWorksOn('Turbo'), isTrue);
    });

    test('updates the same shop and can clear the link', () async {
      final controller = create(shop: existing);
      await pumpEventQueue();
      controller
        ..updateName('New name')
        ..updateMapsUrl('')
        ..toggleWorksOn('Turbo');

      expect(controller.save(), isTrue);
      final saved = shops.shops.single;
      expect(saved.id, 'shop-1');
      expect(saved.name, 'New name');
      expect(saved.mapsUrl, isNull);
      expect(saved.worksOn, [BuiltInCategories.tyres]);
    });

    test('deleting removes only the shop and leaves its repairs', () {
      final repairs = FakeRepairRepository();
      repairs.addRepair(
        'a',
        Repair(
          id: '',
          title: 'Brake pads',
          category: BuiltInCategories.brakes,
          shopId: 'shop-1',
          date: DateTime(2026, 5, 1),
          odometer: 51000,
          costEgp: 1200,
        ),
      );
      final controller = create(shop: existing);

      expect(controller.delete(), isTrue);
      expect(shops.shops, isEmpty);
      // The repair keeps its shop id; the list simply shows no shop name.
      expect(repairs.repairs['a']!.single.shopId, 'shop-1');
      expect(controller.delete(), isFalse);
    });
  });

  test('delete does nothing when adding a shop', () {
    expect(create().delete(), isFalse);
  });
}
