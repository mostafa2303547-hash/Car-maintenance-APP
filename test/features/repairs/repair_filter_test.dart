import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/features/repairs/controllers/repair_filter.dart';
import 'package:flutter_test/flutter_test.dart';

Repair _repair(
  String id,
  String title,
  String category,
  DateTime date,
  double cost, {
  String? shopId,
}) => Repair(
  id: id,
  title: title,
  category: category,
  shopId: shopId,
  date: date,
  odometer: 50000,
  costEgp: cost,
);

/// The 5 test repairs of the sheet's "Done when", newest first.
final _repairs = [
  _repair(
    'r5',
    'Brake pads',
    BuiltInCategories.brakes,
    DateTime(2026, 11, 20),
    1500,
    shopId: 'fast',
  ),
  _repair(
    'r4',
    'Oil change',
    BuiltInCategories.oilFilter,
    DateTime(2026, 8, 3),
    800,
    shopId: 'star',
  ),
  _repair(
    'r3',
    'New tyres',
    BuiltInCategories.tyres,
    DateTime(2026, 2, 14),
    6000,
  ),
  _repair(
    'r2',
    'Oil filter',
    BuiltInCategories.oilFilter,
    DateTime(2025, 12, 30),
    250.5,
    shopId: 'fast',
  ),
  _repair(
    'r1',
    'Car wash',
    BuiltInCategories.other,
    DateTime(2025, 6, 1),
    100,
    shopId: 'deleted-shop',
  ),
];

const _shopNames = {'fast': 'Fast Fix', 'star': 'Star Garage'};

List<String> _ids(RepairFilter filter) => [
  for (final r in filter.apply(_repairs, _shopNames)) r.id,
];

void main() {
  test('no filter shows every repair, in order', () {
    expect(_ids(RepairFilter.none), ['r5', 'r4', 'r3', 'r2', 'r1']);
    expect(RepairFilter.none.isEmpty, isTrue);
  });

  group('search', () {
    test('matches the title, ignoring case and spaces', () {
      expect(_ids(const RepairFilter(query: '  OIL ')), ['r4', 'r2']);
    });

    test('matches the shop name', () {
      expect(_ids(const RepairFilter(query: 'fast fix')), ['r5', 'r2']);
    });

    test('a deleted shop matches no shop name', () {
      expect(_ids(const RepairFilter(query: 'deleted')), isEmpty);
    });
  });

  test('category', () {
    expect(_ids(const RepairFilter(category: BuiltInCategories.oilFilter)), [
      'r4',
      'r2',
    ]);
    expect(_ids(const RepairFilter(category: BuiltInCategories.other)), ['r1']);
  });

  test('date range includes both days', () {
    final filter = RepairFilter(
      from: DateTime(2026, 2, 14),
      to: DateTime(2026, 8, 3),
    );
    expect(_ids(filter), ['r4', 'r3']);
  });

  test('cost range includes both ends', () {
    expect(_ids(const RepairFilter(minCost: 250.5, maxCost: 1500)), [
      'r5',
      'r4',
      'r2',
    ]);
    expect(_ids(const RepairFilter(minCost: 1000)), ['r5', 'r3']);
    expect(_ids(const RepairFilter(maxCost: 100)), ['r1']);
  });

  test(
    'a cost range is invalid only when the minimum is above the maximum',
    () {
      expect(RepairFilter.isCostRangeValid(null, null), isTrue);
      expect(RepairFilter.isCostRangeValid(500, null), isTrue);
      expect(RepairFilter.isCostRangeValid(null, 500), isTrue);
      expect(RepairFilter.isCostRangeValid(250.5, 1500), isTrue);
      expect(RepairFilter.isCostRangeValid(1500, 1500), isTrue);
      expect(RepairFilter.isCostRangeValid(1500.01, 1500), isFalse);
    },
  );

  test('shop', () {
    expect(_ids(const RepairFilter(shopId: 'fast')), ['r5', 'r2']);
  });

  test('every filter together', () {
    final filter = RepairFilter(
      query: 'oil',
      category: BuiltInCategories.oilFilter,
      from: DateTime(2025, 1, 1),
      to: DateTime(2026, 12, 31),
      minCost: 200,
      maxCost: 500,
      shopId: 'fast',
    );
    expect(_ids(filter), ['r2']);
    expect(filter.moreFiltersCount, 3);
    expect(filter.isEmpty, isFalse);
  });

  test('category counts follow every filter except the category', () {
    const filter = RepairFilter(
      shopId: 'fast',
      category: BuiltInCategories.tyres,
    );
    expect(filter.categoryCounts(_repairs, _shopNames), {
      BuiltInCategories.brakes: 1,
      BuiltInCategories.oilFilter: 1,
    });
    expect(filter.countWithoutCategory(_repairs, _shopNames), 2);
  });

  test('copyWith can clear a value', () {
    const filter = RepairFilter(shopId: 'fast', query: 'oil');
    final cleared = filter.copyWith(shopId: () => null);
    expect(cleared.shopId, isNull);
    expect(cleared.query, 'oil');
  });

  group('totals', () {
    test('sum the cost, count, and this calendar year', () {
      final totals = RepairTotals.of(_repairs, DateTime(2026, 12, 15));
      expect(totals.totalCost, 8650.5);
      expect(totals.count, 5);
      expect(totals.thisYearCost, 8300);
      expect(totals.thisYearCount, 3);
    });

    test('agree with the filtered list', () {
      const filter = RepairFilter(category: BuiltInCategories.oilFilter);
      final totals = RepairTotals.of(
        filter.apply(_repairs, _shopNames),
        DateTime(2026, 12, 15),
      );
      expect(totals.totalCost, 1050.5);
      expect(totals.count, 2);
      expect(totals.thisYearCost, 800);
      expect(totals.thisYearCount, 1);
    });

    test('are zero for no repairs', () {
      final totals = RepairTotals.of(const [], DateTime(2026, 12, 15));
      expect(totals.totalCost, 0);
      expect(totals.count, 0);
    });
  });
}
