// Only these: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show immutable;

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/part.dart';
import '../../../core/models/part_status.dart';
import '../../../core/services/reminder_calculator.dart';
import 'car_parts_controller.dart';

/// One card of the category grid.
@immutable
class CategoryTile {
  const CategoryTile({
    required this.key,
    this.customName,
    required this.status,
    required this.partCount,
    this.worstPart,
    this.worstReminder,
  });

  /// A BuiltInCategories key or a custom category id.
  final String key;

  /// The user's own name of a custom category; null for a built-in one
  /// (its name comes from the ARB files).
  final String? customName;
  bool get isBuiltIn => customName == null;

  /// The worst part's status; [PartStatus.noParts] when the category is
  /// empty.
  final PartStatus status;
  final int partCount;

  /// The most urgent part and its reminder; null when the category is empty.
  final Part? worstPart;
  final Reminder? worstReminder;
}

/// The category grid on the Maintenance tab ("Vehicle status"): the 6
/// built-in categories, then the selected car's custom categories, each with
/// its worst part's status and reminder.
class CategoriesController extends CarPartsController {
  CategoriesController({
    required super.selectedCar,
    required super.parts,
    required super.categories,
    super.calculator,
    super.now,
  });

  List<CategoryTile> _tiles = const [];

  /// Built-in categories in BuiltInCategories.all order, then the custom
  /// ones by name. Empty while loading or without a car.
  List<CategoryTile> get tiles => _tiles;

  @override
  void onDataChanged() {
    if (!isReady) {
      _tiles = const [];
      return;
    }

    final byCategory = <String, List<PartReminder>>{};
    for (final entry in partReminders) {
      byCategory.putIfAbsent(entry.part.category, () => []).add(entry);
    }

    CategoryTile tile(String key, {String? customName}) {
      final sorted = calculator.sortByUrgency(
        byCategory[key] ?? const <PartReminder>[],
        (entry) => entry.reminder,
      );
      final worst = sorted.isEmpty ? null : sorted.first;
      return CategoryTile(
        key: key,
        customName: customName,
        status: calculator.categoryStatus([
          for (final entry in sorted) entry.reminder.status,
        ]),
        partCount: sorted.length,
        worstPart: worst?.part,
        worstReminder: worst?.reminder,
      );
    }

    _tiles = [
      for (final key in BuiltInCategories.all) tile(key),
      for (final category in customCategories)
        tile(category.id, customName: category.name),
    ];
  }
}
