import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/features/repairs/controllers/spending_insights.dart';
import 'package:flutter_test/flutter_test.dart';

Repair _repair(String category, DateTime date, double cost, {String? shop}) =>
    Repair(
      id: '$category-$date',
      title: 'Repair',
      category: category,
      shopId: shop,
      date: date,
      odometer: 50000,
      costEgp: cost,
    );

final _repairs = [
  _repair(BuiltInCategories.brakes, DateTime(2026, 11, 20), 1500, shop: 'fast'),
  _repair(
    BuiltInCategories.oilFilter,
    DateTime(2026, 11, 3),
    800,
    shop: 'star',
  ),
  _repair(BuiltInCategories.tyres, DateTime(2026, 2, 14), 6000),
  _repair(
    BuiltInCategories.oilFilter,
    DateTime(2025, 12, 30),
    250.5,
    shop: 'fast',
  ),
  _repair(BuiltInCategories.other, DateTime(2025, 6, 1), 100, shop: 'gone'),
];

double _sum(Iterable<double> amounts) => amounts.fold(0, (a, b) => a + b);

void main() {
  final insights = SpendingInsights.of(_repairs, {'fast', 'star'});

  test('the total is every repair\'s cost', () {
    expect(insights.total, 8650.5);
  });

  test('every chart adds up to the list total', () {
    expect(_sum(insights.byMonth.map((m) => m.amount)), insights.total);
    expect(_sum(insights.byCategory.map((g) => g.amount)), insights.total);
    expect(_sum(insights.byShop.map((g) => g.amount)), insights.total);
    expect(insights.byMonth.fold(0, (n, m) => n + m.count), 5);
  });

  test('by month: oldest first, repairs of one month together', () {
    expect(
      [for (final m in insights.byMonth) m.month],
      [
        DateTime(2025, 6),
        DateTime(2025, 12),
        DateTime(2026, 2),
        DateTime(2026, 11),
      ],
    );
    expect(insights.byMonth.last.amount, 2300);
    expect(insights.byMonth.last.count, 2);
  });

  test('by category: highest first', () {
    expect(
      [for (final g in insights.byCategory) (g.key, g.amount)],
      [
        (BuiltInCategories.tyres, 6000.0),
        (BuiltInCategories.brakes, 1500.0),
        (BuiltInCategories.oilFilter, 1050.5),
        (BuiltInCategories.other, 100.0),
      ],
    );
  });

  test('by shop: no shop and deleted shops are grouped together', () {
    expect(
      [for (final g in insights.byShop) (g.key, g.amount, g.count)],
      [
        (SpendingInsights.noShop, 6100.0, 2),
        ('fast', 1750.5, 2),
        ('star', 800.0, 1),
      ],
    );
  });

  test('no repairs: empty', () {
    final empty = SpendingInsights.of(const [], const {});
    expect(empty.isEmpty, isTrue);
    expect(empty.total, 0);
    expect(empty.byShop, isEmpty);
  });
}
