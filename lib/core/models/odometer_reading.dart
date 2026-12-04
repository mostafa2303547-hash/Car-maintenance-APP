/// How an odometer reading was entered. Stored by [name].
enum ReadingSource { camera, manual }

/// One odometer reading, kept as history.
/// Stored at users/{uid}/cars/{carId}/readings/{id}.
class OdometerReading {
  const OdometerReading({
    required this.id,
    required this.value,
    required this.date,
    required this.source,
  });

  final String id;

  /// Odometer in km.
  final int value;
  final DateTime date;
  final ReadingSource source;

  factory OdometerReading.fromMap(String id, Map<String, dynamic> map) {
    return OdometerReading(
      id: id,
      value: (map['value'] as num).toInt(),
      date: map['date'] as DateTime,
      source: ReadingSource.values.byName(map['source'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {'value': value, 'date': date, 'source': source.name};
  }

  OdometerReading copyWith({
    String? id,
    int? value,
    DateTime? date,
    ReadingSource? source,
  }) {
    return OdometerReading(
      id: id ?? this.id,
      value: value ?? this.value,
      date: date ?? this.date,
      source: source ?? this.source,
    );
  }
}
