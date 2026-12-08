// TODO(1.5): temporary stand-in, delete when task 1.5 is merged
//
// What the maintenance controllers need from task 1.5. The method names and
// signatures copy core/data (PartRepository, CategoryRepository), so after
// 1.5 the controllers take the real repositories and SelectedCarController
// instead.
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';

/// The car chosen with the car switcher; null when the user has no car.
abstract interface class TempSelectedCar {
  Stream<Car?> watchSelectedCar();
}

/// A car's parts.
abstract interface class TempPartRepository {
  Stream<List<Part>> watchParts(String carId);

  /// Returns the new part's id.
  String addPart(String carId, Part part);
  void updatePart(String carId, Part part);
  void deletePart(String carId, String partId);

  /// "Mark as changed": the last change becomes the car's current odometer
  /// and today. Creates no repair and no reading.
  void markPartChanged(Car car, Part part);
}

/// A car's custom categories, sorted by name.
abstract interface class TempCategoryRepository {
  Stream<List<Category>> watchCategories(String carId);

  /// Returns the new category's id.
  String addCategory(String carId, String name);
  Future<void> renameCategory(String carId, Category category, String newName);

  /// Also deletes the category's parts.
  Future<void> deleteCategory(String carId, String categoryId);
}
