// Only this: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show immutable;

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/part.dart';
import '../../../core/services/reminder_calculator.dart';
import 'car_parts_controller.dart';

/// One reminder card: a part, its reminder and, for a custom category, the
/// category's name.
@immutable
class ReminderItem {
  const ReminderItem({
    required this.part,
    required this.reminder,
    this.customCategoryName,
  });

  final Part part;
  final Reminder reminder;

  /// Null when the part is in a built-in category (its name comes from the
  /// ARB files).
  final String? customCategoryName;
}

/// One filter chip, for example "Braking System (1)".
@immutable
class CategoryFilter {
  const CategoryFilter({
    required this.key,
    this.customName,
    required this.count,
  });

  /// A BuiltInCategories key or a custom category id.
  final String key;

  /// Null for a built-in category.
  final String? customName;

  /// How many parts the category has.
  final int count;
}

/// The reminders list: filter chips with counts and the reminders of the
/// selected category, most urgent first. Used by the section on the
/// Maintenance tab and by the See all screen.
class RemindersController extends CarPartsController {
  RemindersController({
    required super.selectedCar,
    required super.parts,
    required super.categories,
    super.calculator,
    super.now,
    String? initialCategory,
  }) : _selectedCategory = initialCategory;

  /// How many reminders the Maintenance tab shows before See all.
  static const previewCount = 3;

  String? _selectedCategory;
  String? _lastCarId;
  List<CategoryFilter> _filters = const [];
  List<ReminderItem> _all = const [];
  List<ReminderItem> _items = const [];

  /// Every part, for the "All (n)" chip.
  int get totalCount => _all.length;

  /// Categories that have parts: built-in ones in grid order, then custom
  /// ones by name.
  List<CategoryFilter> get filters => _filters;

  /// The selected chip's category; null for All.
  String? get selectedCategory => _selectedCategory;

  /// The selected category's reminders (all of them for All), most urgent
  /// first.
  List<ReminderItem> get items => _items;

  /// The first [previewCount] of [items].
  List<ReminderItem> get previewItems => _items.take(previewCount).toList();

  /// Shows only [key]'s reminders; null shows all. A category with no parts
  /// shows all.
  void selectCategory(String? key) {
    _selectedCategory = key;
    _applyFilter();
    notifyListeners();
  }

  @override
  void onDataChanged() {
    final carId = car?.id;
    if (carId != null) {
      // Another car: its categories differ, so start from All.
      if (_lastCarId != null && carId != _lastCarId) _selectedCategory = null;
      _lastCarId = carId;
    }
    if (!isReady) {
      _filters = const [];
      _all = const [];
      _items = const [];
      return;
    }

    final counts = <String, int>{};
    for (final entry in partReminders) {
      counts.update(entry.part.category, (n) => n + 1, ifAbsent: () => 1);
    }
    _filters = [
      for (final key in BuiltInCategories.all)
        if (counts.containsKey(key))
          CategoryFilter(key: key, count: counts[key]!),
      for (final category in customCategories)
        if (counts.containsKey(category.id))
          CategoryFilter(
            key: category.id,
            customName: category.name,
            count: counts[category.id]!,
          ),
    ];

    _all = [
      for (final entry in calculator.sortByUrgency(
        partReminders,
        (entry) => entry.reminder,
      ))
        ReminderItem(
          part: entry.part,
          reminder: entry.reminder,
          customCategoryName: customNameOf(entry.part.category),
        ),
    ];
    _applyFilter();
  }

  void _applyFilter() {
    if (!isReady) return;
    final selected = _selectedCategory;
    if (selected != null && !_filters.any((f) => f.key == selected)) {
      // The category has no parts (any more): back to All.
      _selectedCategory = null;
    }
    final key = _selectedCategory;
    _items = key == null
        ? _all
        : [
            for (final item in _all)
              if (item.part.category == key) item,
          ];
  }
}
