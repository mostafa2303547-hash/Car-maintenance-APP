/// A user's car. Stored at users/{uid}/cars/{id}.
class Car {
  const Car({
    required this.id,
    required this.name,
    required this.currentOdometer,
    required this.lastReadingDate,
    this.weeklyKm,
    required this.createdAt,
  });

  /// Firestore document id. Empty for a car that is not saved yet.
  final String id;
  final String name;

  /// Latest odometer reading in km. Entered once when the car is added; after
  /// that only a saved reading (scan or manual entry) changes it. Editing the
  /// car never does.
  final int currentOdometer;
  final DateTime lastReadingDate;

  /// Optional. Empty (or 0): reminders give "Y km left" only, with no date
  /// from the km side.
  final int? weeklyKm;
  final DateTime createdAt;

  factory Car.fromMap(String id, Map<String, dynamic> map) {
    return Car(
      id: id,
      name: map['name'] as String,
      currentOdometer: (map['currentOdometer'] as num).toInt(),
      lastReadingDate: map['lastReadingDate'] as DateTime,
      weeklyKm: (map['weeklyKm'] as num?)?.toInt(),
      createdAt: map['createdAt'] as DateTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'currentOdometer': currentOdometer,
      'lastReadingDate': lastReadingDate,
      'weeklyKm': weeklyKm,
      'createdAt': createdAt,
    };
  }

  /// Nullable fields take a function so they can be cleared:
  /// `car.copyWith(weeklyKm: () => null)`.
  Car copyWith({
    String? id,
    String? name,
    int? currentOdometer,
    DateTime? lastReadingDate,
    int? Function()? weeklyKm,
    DateTime? createdAt,
  }) {
    return Car(
      id: id ?? this.id,
      name: name ?? this.name,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      lastReadingDate: lastReadingDate ?? this.lastReadingDate,
      weeklyKm: weeklyKm != null ? weeklyKm() : this.weeklyKm,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
