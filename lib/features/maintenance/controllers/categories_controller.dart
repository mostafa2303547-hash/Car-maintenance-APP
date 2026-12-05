// Only these: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show immutable;

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';
import '../../../core/models/part_status.dart';
import '../../../core/services/reminder_calculator.dart';
import 'car_parts_controller.dart';

/// Why a custom category name is not accepted. The view turns it into text.
enum CategoryNameError {
  empty,

  /// Another custom category of the same car has this name (case ignored).
  taken,
}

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
/// its worst part's status and reminder. Also adds, renames and deletes the
/// custom categories; the built-in ones cannot be renamed or deleted.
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

  /// Why [name] cannot be a custom category name of the selected car, or
  /// null when it can. [renamingId] is the category being renamed: it may
  /// keep its own name.
  CategoryNameError? checkCategoryName(String name, {String? renamingId}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return CategoryNameError.empty;
    final lower = trimmed.toLowerCase();
    for (final category in customCategories) {
      if (category.id != renamingId &&
          category.name.trim().toLowerCase() == lower) {
        return CategoryNameError.taken;
      }
    }
    return null;
  }

  /// Adds a custom category to the selected car only. Returns false when the
  /// name is not accepted ([checkCategoryName]) or there is no car.
  bool addCategory(String name) {
    final car = this.car;
    if (car == null || !isReady || checkCategoryName(name) != null) {
      return false;
    }
    categoryRepository.addCategory(car.id, name.trim());
    return true;
  }

  /// Renames custom category [categoryId]. An unchanged name writes nothing.
  /// Returns false for a name that is not accepted, a built-in or unknown
  /// category, or no car.
  Future<bool> renameCategory(String categoryId, String name) async {
    final car = this.car;
    final category = _customCategory(categoryId);
    if (car == null ||
        category == null ||
        checkCategoryName(name, renamingId: categoryId) != null) {
      return false;
    }
    final trimmed = name.trim();
    if (trimmed != category.name) {
      // The repository also renames it in every shop's worksOn.
      await categoryRepository.renameCategory(car.id, category, trimmed);
    }
    return true;
  }

  /// Deletes custom category [categoryId] and its parts
  /// ([partCountOf] says how many). Returns false for a built-in or unknown
  /// category, or no car.
  Future<bool> deleteCategory(String categoryId) async {
    final car = this.car;
    if (car == null || _customCategory(categoryId) == null) return false;
    await categoryRepository.deleteCategory(car.id, categoryId);
    return true;
  }

  /// The car's custom category [id]; null for a built-in key or an unknown
  /// id.
  Category? _customCategory(String id) {
    for (final category in customCategories) {
      if (category.id == id) return category;
    }
    return null;
  }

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
