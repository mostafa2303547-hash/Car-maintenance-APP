import '../../../core/models/part.dart';
import '../../../core/services/reminder_calculator.dart';
import 'car_parts_controller.dart';

/// The part details screen: one part of the selected car with its reminder.
/// Follows the part live, so edits and new odometer readings show at once.
class PartDetailsController extends CarPartsController {
  PartDetailsController({
    required this.partId,
    required super.selectedCar,
    required super.parts,
    required super.categories,
    super.calculator,
    super.now,
  });

  final String partId;

  PartReminder? _entry;

  /// Null while loading, or when the part does not exist ([notFound]).
  Part? get part => _entry?.part;
  Reminder? get reminder => _entry?.reminder;

  /// The custom category's name; null for a built-in category.
  String? get customCategoryName {
    final part = this.part;
    return part == null ? null : customNameOf(part.category);
  }

  /// Everything has loaded but the part is not there, for example after it
  /// was deleted.
  bool get notFound => !isLoading && !hasError && _entry == null;

  /// "Mark as changed": the part's last change becomes the car's current
  /// odometer and today. Creates no repair (this controller has no repair
  /// repository). Returns false while loading or when the part is gone.
  /// The date [markAsChanged] records: today.
  DateTime get markChangedDate => today();

  bool markAsChanged() {
    final car = this.car;
    final part = this.part;
    if (car == null || part == null) return false;
    partRepository.markPartChanged(car, part);
    return true;
  }

  @override
  void onDataChanged() {
    _entry = null;
    for (final entry in partReminders) {
      if (entry.part.id == partId) {
        _entry = entry;
        break;
      }
    }
  }
}
