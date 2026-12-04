/// A repair or service the user paid for.
/// Stored at users/{uid}/cars/{carId}/repairs/{id}.
///
/// Adding a repair never changes a part or the car's odometer.
class Repair {
  const Repair({
    required this.id,
    required this.title,
    required this.category,
    this.shopId,
    required this.date,
    required this.odometer,
    required this.costEgp,
    this.notes = '',
  });

  final String id;
  final String title;

  /// A BuiltInCategories key, the car's custom Category id, or
  /// BuiltInCategories.other.
  final String category;

  /// The shop that did the repair (users/{uid}/shops/{shopId}). Optional.
  /// The shop may have been deleted since: then no shop name is shown.
  final String? shopId;
  final DateTime date;

  /// Odometer in km when the repair was done.
  final int odometer;
  final double costEgp;

  /// Empty when the user wrote none.
  final String notes;

  factory Repair.fromMap(String id, Map<String, dynamic> map) {
    return Repair(
      id: id,
      title: map['title'] as String,
      category: map['category'] as String,
      shopId: map['shopId'] as String?,
      date: map['date'] as DateTime,
      odometer: (map['odometer'] as num).toInt(),
      costEgp: (map['costEgp'] as num).toDouble(),
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'shopId': shopId,
      'date': date,
      'odometer': odometer,
      'costEgp': costEgp,
      'notes': notes,
    };
  }

  /// `shopId` takes a function so it can be cleared:
  /// `repair.copyWith(shopId: () => null)`.
  Repair copyWith({
    String? id,
    String? title,
    String? category,
    String? Function()? shopId,
    DateTime? date,
    int? odometer,
    double? costEgp,
    String? notes,
  }) {
    return Repair(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      shopId: shopId != null ? shopId() : this.shopId,
      date: date ?? this.date,
      odometer: odometer ?? this.odometer,
      costEgp: costEgp ?? this.costEgp,
      notes: notes ?? this.notes,
    );
  }
}
