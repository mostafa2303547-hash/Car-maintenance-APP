import '../../../core/models/repair.dart';

/// Money spent in one month: [month] is its first day.
class MonthSpending {
  const MonthSpending(this.month, this.amount, this.count);

  final DateTime month;
  final double amount;
  final int count;
}

/// Money spent in one group: a category key, or a shop id ([noShop] for
/// repairs with no shop or a deleted one).
class GroupSpending {
  const GroupSpending(this.key, this.amount, this.count);

  final String key;
  final double amount;
  final int count;
}

/// Spending insights (task 5.5): the repairs shown on the Repairs tab
/// grouped by month, by category and by shop. Pure Dart with unit tests.
///
/// Every grouping holds every repair once, so each chart's total equals
/// [total], the list total for the same filters.
class SpendingInsights {
  const SpendingInsights({
    required this.total,
    required this.byMonth,
    required this.byCategory,
    required this.byShop,
  });

  /// The shop key of repairs with no shop, or whose shop was deleted.
  static const noShop = '';

  /// Groups [repairs]. [knownShopIds] are the user's current shops; any
  /// other shop id counts as [noShop].
  factory SpendingInsights.of(List<Repair> repairs, Set<String> knownShopIds) {
    var total = 0.0;
    final months = <DateTime, (double, int)>{};
    final categories = <String, (double, int)>{};
    final shops = <String, (double, int)>{};
    void add<K>(Map<K, (double, int)> map, K key, double cost) {
      final (amount, count) = map[key] ?? (0.0, 0);
      map[key] = (amount + cost, count + 1);
    }

    for (final repair in repairs) {
      final cost = repair.costEgp;
      total += cost;
      add(months, DateTime(repair.date.year, repair.date.month), cost);
      add(categories, repair.category, cost);
      final shopId = repair.shopId;
      add(
        shops,
        shopId != null && knownShopIds.contains(shopId) ? shopId : noShop,
        cost,
      );
    }

    List<GroupSpending> ranked(Map<String, (double, int)> map) =>
        [
          for (final MapEntry(:key, value: (amount, count)) in map.entries)
            GroupSpending(key, amount, count),
        ]..sort((a, b) {
          final byAmount = b.amount.compareTo(a.amount);
          return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
        });

    return SpendingInsights(
      total: total,
      byMonth: [
        for (final MapEntry(:key, value: (amount, count)) in months.entries)
          MonthSpending(key, amount, count),
      ]..sort((a, b) => a.month.compareTo(b.month)),
      byCategory: ranked(categories),
      byShop: ranked(shops),
    );
  }

  /// Sum of every repair's cost.
  final double total;

  /// Oldest month first; only months with repairs.
  final List<MonthSpending> byMonth;

  /// Highest spending first.
  final List<GroupSpending> byCategory;

  /// Highest spending first; [noShop] groups repairs without a known shop.
  final List<GroupSpending> byShop;

  bool get isEmpty => byMonth.isEmpty;
}
