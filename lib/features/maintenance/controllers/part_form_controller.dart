import '../../../core/models/built_in_categories.dart';
import '../../../core/models/part.dart';
import 'car_parts_controller.dart';

/// Why a part form field is not accepted. The view turns it into text.
enum PartFormError {
  nameEmpty,
  categoryMissing,

  /// Neither interval is set.
  intervalMissing,

  /// Not a whole number above 0.
  numberInvalid,
  odometerMissing,
  odometerAboveCurrent,
  dateMissing,
  dateInFuture,
  notifyPercentOutOfRange,
}

/// The route argument of AppRoutes.partForm: add a part to a category, or
/// edit a part.
class PartFormArguments {
  const PartFormArguments.add(String this.category) : part = null;
  const PartFormArguments.edit(Part this.part) : category = null;

  final String? category;
  final Part? part;
}

/// The add / edit part form of the selected car.
///
/// Adding pre-fills only the category and [Part.defaultNotifyPercent]
/// (CLAUDE.md). The view keeps the text fields and reports every change with
/// the `update...` methods; errors show after the first [save].
class PartFormController extends CarPartsController {
  PartFormController({
    required super.selectedCar,
    required super.parts,
    required super.categories,
    String? initialCategory,
    Part? part,
    super.calculator,
    super.now,
  }) : _part = part,
       _name = part?.name ?? '',
       _category = part?.category ?? initialCategory,
       _intervalKmText = part?.intervalKm?.toString() ?? '',
       _intervalMonthsText = part?.intervalMonths?.toString() ?? '',
       _lastChangeOdometerText = part?.lastChangeOdometer.toString() ?? '',
       _lastChangeDate = part?.lastChangeDate,
       _notifyPercentText = (part?.notifyPercent ?? Part.defaultNotifyPercent)
           .toString();

  /// The part being edited; null when adding.
  final Part? _part;

  String _name;
  String? _category;
  String _intervalKmText;
  String _intervalMonthsText;
  String _lastChangeOdometerText;
  DateTime? _lastChangeDate;
  String _notifyPercentText;

  var _submitted = false;
  var _done = false;

  bool get isEditing => _part != null;

  /// The part being edited; null when adding.
  Part? get part => _part;

  // Current values. The view fills its text fields from them once.
  String get name => _name;
  String get intervalKmText => _intervalKmText;
  String get intervalMonthsText => _intervalMonthsText;
  String get lastChangeOdometerText => _lastChangeOdometerText;
  DateTime? get lastChangeDate => _lastChangeDate;
  String get notifyPercentText => _notifyPercentText;

  /// The chosen category, or null when it is not one of [categoryKeys] (for
  /// example a custom category that was deleted).
  String? get category {
    final category = _category;
    return category != null && categoryKeys.contains(category)
        ? category
        : null;
  }

  /// The categories to choose from: the 6 built-in ones in grid order, then
  /// the car's custom categories.
  List<String> get categoryKeys => [
    ...BuiltInCategories.all,
    for (final category in customCategories) category.id,
  ];

  /// The car's current odometer: the highest last-change odometer allowed.
  int? get currentOdometer => car?.currentOdometer;

  /// Today without the time: the latest last-change date allowed.
  DateTime get latestDate => _dateOnly(today());

  void updateName(String value) => _set(() => _name = value);
  void selectCategoryKey(String key) => _set(() => _category = key);
  void updateIntervalKm(String value) => _set(() => _intervalKmText = value);
  void updateIntervalMonths(String value) =>
      _set(() => _intervalMonthsText = value);
  void updateLastChangeOdometer(String value) =>
      _set(() => _lastChangeOdometerText = value);
  void updateLastChangeDate(DateTime value) =>
      _set(() => _lastChangeDate = value);
  void updateNotifyPercent(String value) =>
      _set(() => _notifyPercentText = value);

  // Each error is null until the first save, then follows the values.
  PartFormError? get nameError => _shown(_nameError());
  PartFormError? get categoryError => _shown(_categoryError());
  PartFormError? get intervalKmError => _shown(_intervalError(_intervalKmText));
  PartFormError? get intervalMonthsError =>
      _shown(_intervalError(_intervalMonthsText));
  PartFormError? get odometerError => _shown(_odometerError());
  PartFormError? get dateError => _shown(_dateError());
  PartFormError? get notifyPercentError => _shown(_notifyPercentError());

  /// Checks every field, then adds or updates the part. Returns false, and
  /// shows the errors, when a value is wrong or the data has not loaded.
  bool save() {
    final car = this.car;
    if (_done || !isReady || car == null) return false;
    _submitted = true;
    final hasErrors = [
      _nameError(),
      _categoryError(),
      _intervalError(_intervalKmText),
      _intervalError(_intervalMonthsText),
      _odometerError(),
      _dateError(),
      _notifyPercentError(),
    ].any((error) => error != null);
    if (hasErrors) {
      notifyListeners();
      return false;
    }

    final part = Part(
      id: _part?.id ?? '',
      name: _name.trim(),
      category: _category!,
      intervalKm: parseWholeNumber(_intervalKmText),
      intervalMonths: parseWholeNumber(_intervalMonthsText),
      lastChangeOdometer: parseWholeNumber(_lastChangeOdometerText)!,
      lastChangeDate: _lastChangeDate!,
      notifyPercent: parseWholeNumber(_notifyPercentText)!,
    );
    if (isEditing) {
      partRepository.updatePart(car.id, part);
    } else {
      partRepository.addPart(car.id, part);
    }
    _done = true;
    return true;
  }

  /// Deletes the part being edited. Returns false when adding.
  bool delete() {
    final part = _part;
    final car = this.car;
    if (_done || part == null || car == null) return false;
    partRepository.deletePart(car.id, part.id);
    _done = true;
    return true;
  }

  /// [text] as a whole number, or null. Accepts Arabic-Indic digits
  /// (٠-٩ and ۰-۹), which some Arabic keyboards type.
  static int? parseWholeNumber(String text) {
    final western = text.trim().replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final code = match[0]!.codeUnitAt(0);
      final zero = code >= 0x06F0 ? 0x06F0 : 0x0660;
      return String.fromCharCode(0x30 + code - zero);
    });
    if (!RegExp(r'^\d+$').hasMatch(western)) return null;
    return int.tryParse(western);
  }

  @override
  void onDataChanged() {}

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  PartFormError? _shown(PartFormError? error) => _submitted ? error : null;

  PartFormError? _nameError() =>
      _name.trim().isEmpty ? PartFormError.nameEmpty : null;

  PartFormError? _categoryError() =>
      category == null ? PartFormError.categoryMissing : null;

  /// [text] is one interval; the other one counts for intervalMissing.
  PartFormError? _intervalError(String text) {
    if (text.trim().isNotEmpty) {
      final value = parseWholeNumber(text);
      return value == null || value < 1 ? PartFormError.numberInvalid : null;
    }
    final bothEmpty =
        _intervalKmText.trim().isEmpty && _intervalMonthsText.trim().isEmpty;
    return bothEmpty ? PartFormError.intervalMissing : null;
  }

  PartFormError? _odometerError() {
    if (_lastChangeOdometerText.trim().isEmpty) {
      return PartFormError.odometerMissing;
    }
    final value = parseWholeNumber(_lastChangeOdometerText);
    if (value == null) return PartFormError.numberInvalid;
    final current = currentOdometer;
    if (current != null && value > current) {
      return PartFormError.odometerAboveCurrent;
    }
    return null;
  }

  PartFormError? _dateError() {
    final date = _lastChangeDate;
    if (date == null) return PartFormError.dateMissing;
    return _dateOnly(date).isAfter(latestDate)
        ? PartFormError.dateInFuture
        : null;
  }

  PartFormError? _notifyPercentError() {
    final value = parseWholeNumber(_notifyPercentText);
    return value == null ||
            value < Part.minNotifyPercent ||
            value > Part.maxNotifyPercent
        ? PartFormError.notifyPercentOutOfRange
        : null;
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
