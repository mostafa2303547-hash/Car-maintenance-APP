/// A part the user tracks, e.g. "Engine oil" in Oil & Filter.
/// Stored at users/{uid}/cars/{carId}/parts/{id}.
///
/// The app never creates parts: the user adds each one and enters every
/// value. The part form pre-fills only the category and [notifyPercent]
/// ([defaultNotifyPercent]).
class Part {
  const Part({
    required this.id,
    required this.name,
    required this.category,
    this.intervalKm,
    this.intervalMonths,
    required this.lastChangeOdometer,
    required this.lastChangeDate,
    this.notifyPercent = defaultNotifyPercent,
  });

  static const defaultNotifyPercent = 10;
  static const minNotifyPercent = 1;
  static const maxNotifyPercent = 50;

  final String id;

  /// The user's own name for the part.
  final String name;

  /// A BuiltInCategories key or a custom Category id.
  final String category;

  /// Change every [intervalKm] km and/or every [intervalMonths] months.
  /// At least one of the two is set (the part form checks it).
  final int? intervalKm;
  final int? intervalMonths;

  /// Odometer and date of the last change. The odometer is not above the
  /// car's current odometer and the date is not in the future (the part form
  /// checks it).
  final int lastChangeOdometer;
  final DateTime lastChangeDate;

  /// Remind this many percent of the interval before the part is due
  /// ([minNotifyPercent]-[maxNotifyPercent]).
  final int notifyPercent;

  factory Part.fromMap(String id, Map<String, dynamic> map) {
    return Part(
      id: id,
      name: map['name'] as String,
      category: map['category'] as String,
      intervalKm: (map['intervalKm'] as num?)?.toInt(),
      intervalMonths: (map['intervalMonths'] as num?)?.toInt(),
      lastChangeOdometer: (map['lastChangeOdometer'] as num).toInt(),
      lastChangeDate: map['lastChangeDate'] as DateTime,
      notifyPercent:
          (map['notifyPercent'] as num?)?.toInt() ?? defaultNotifyPercent,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'intervalKm': intervalKm,
      'intervalMonths': intervalMonths,
      'lastChangeOdometer': lastChangeOdometer,
      'lastChangeDate': lastChangeDate,
      'notifyPercent': notifyPercent,
    };
  }

  /// The intervals take a function so they can be cleared:
  /// `part.copyWith(intervalMonths: () => null)`.
  Part copyWith({
    String? id,
    String? name,
    String? category,
    int? Function()? intervalKm,
    int? Function()? intervalMonths,
    int? lastChangeOdometer,
    DateTime? lastChangeDate,
    int? notifyPercent,
  }) {
    return Part(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      intervalKm: intervalKm != null ? intervalKm() : this.intervalKm,
      intervalMonths: intervalMonths != null
          ? intervalMonths()
          : this.intervalMonths,
      lastChangeOdometer: lastChangeOdometer ?? this.lastChangeOdometer,
      lastChangeDate: lastChangeDate ?? this.lastChangeDate,
      notifyPercent: notifyPercent ?? this.notifyPercent,
    );
  }
}
