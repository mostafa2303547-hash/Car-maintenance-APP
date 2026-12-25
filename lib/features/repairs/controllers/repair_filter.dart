import '../../../core/models/repair.dart';

/// The Repairs tab's search and filters (task 5.3). Pure Dart, so the
/// filter logic has its own unit tests: no Flutter, no Firebase.
///
/// Every condition left empty (null or '') lets every repair through.
class RepairFilter {
  const RepairFilter({
    this.query = '',
    this.category,
    this.from,
    this.to,
    this.minCost,
    this.maxCost,
    this.shopId,
  });

  /// Matches the title or the shop name, ignoring case and spaces around.
  final String query;

  /// A category key (built-in, custom id or `other`); null for All.
  final String? category;

  /// First and last day of the date range, both included.
  final DateTime? from;
  final DateTime? to;

  /// Cost range in EGP, both ends included.
  final double? minCost;
  final double? maxCost;

  /// Only repairs done at this shop.
  final String? shopId;

  static const none = RepairFilter();

  /// False when both ends are set and the minimum is above the maximum: the
  /// More filters sheet then shows an error instead of applying the range.
  static bool isCostRangeValid(double? minCost, double? maxCost) =>
      minCost == null || maxCost == null || minCost <= maxCost;

  /// How many of the "More filters" (date range, cost range, shop) are set:
  /// shown on the More filters button.
  int get moreFiltersCount => [
    from != null || to != null,
    minCost != null || maxCost != null,
    shopId != null,
  ].where((set) => set).length;

  /// True when nothing filters the list.
  bool get isEmpty =>
      query.trim().isEmpty && category == null && moreFiltersCount == 0;

  /// [shopNames] maps a shop id to its name; a deleted shop is missing.
  bool matches(Repair repair, Map<String, String> shopNames) {
    return _matchesWithoutCategory(repair, shopNames) &&
        (category == null || repair.category == category);
  }

  /// The repairs that match, in the order given.
  List<Repair> apply(List<Repair> repairs, Map<String, String> shopNames) => [
    for (final repair in repairs)
      if (matches(repair, shopNames)) repair,
  ];

  /// How many repairs each category has among the repairs that match every
  /// other filter: the counts on the category chips, so a chip never
  /// promises repairs the other filters hide. Categories with none are left
  /// out. In the order the categories first appear.
  Map<String, int> categoryCounts(
    List<Repair> repairs,
    Map<String, String> shopNames,
  ) {
    final counts = <String, int>{};
    for (final repair in repairs) {
      if (_matchesWithoutCategory(repair, shopNames)) {
        counts.update(repair.category, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  /// The repairs that match every filter except the category: the "All"
  /// chip's count.
  int countWithoutCategory(
    List<Repair> repairs,
    Map<String, String> shopNames,
  ) => repairs.where((r) => _matchesWithoutCategory(r, shopNames)).length;

  bool _matchesWithoutCategory(Repair repair, Map<String, String> shopNames) {
    final text = query.trim().toLowerCase();
    if (text.isNotEmpty) {
      final shopName = shopNames[repair.shopId]?.toLowerCase() ?? '';
      if (!repair.title.toLowerCase().contains(text) &&
          !shopName.contains(text)) {
        return false;
      }
    }
    final day = _dateOnly(repair.date);
    final from = this.from;
    final to = this.to;
    if (from != null && day.isBefore(_dateOnly(from))) return false;
    if (to != null && day.isAfter(_dateOnly(to))) return false;
    final minCost = this.minCost;
    final maxCost = this.maxCost;
    if (minCost != null && repair.costEgp < minCost) return false;
    if (maxCost != null && repair.costEgp > maxCost) return false;
    if (shopId != null && repair.shopId != shopId) return false;
    return true;
  }

  /// A copy with some values changed. The nullable ones take a function so
  /// they can be cleared: `filter.copyWith(shopId: () => null)`.
  RepairFilter copyWith({
    String? query,
    String? Function()? category,
    DateTime? Function()? from,
    DateTime? Function()? to,
    double? Function()? minCost,
    double? Function()? maxCost,
    String? Function()? shopId,
  }) {
    return RepairFilter(
      query: query ?? this.query,
      category: category != null ? category() : this.category,
      from: from != null ? from() : this.from,
      to: to != null ? to() : this.to,
      minCost: minCost != null ? minCost() : this.minCost,
      maxCost: maxCost != null ? maxCost() : this.maxCost,
      shopId: shopId != null ? shopId() : this.shopId,
    );
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}

/// The two cards at the top of the Repairs tab, for the repairs shown.
class RepairTotals {
  const RepairTotals({
    required this.totalCost,
    required this.count,
    required this.thisYearCost,
    required this.thisYearCount,
  });

  /// Sums [repairs]; "this year" is the calendar year of [today].
  factory RepairTotals.of(List<Repair> repairs, DateTime today) {
    var total = 0.0;
    var yearTotal = 0.0;
    var yearCount = 0;
    for (final repair in repairs) {
      total += repair.costEgp;
      if (repair.date.year == today.year) {
        yearTotal += repair.costEgp;
        yearCount++;
      }
    }
    return RepairTotals(
      totalCost: total,
      count: repairs.length,
      thisYearCost: yearTotal,
      thisYearCount: yearCount,
    );
  }

  final double totalCost;
  final int count;
  final double thisYearCost;
  final int thisYearCount;
}
