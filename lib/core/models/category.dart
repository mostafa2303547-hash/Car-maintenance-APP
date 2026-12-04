/// A custom category the user added to one car. Stored at
/// users/{uid}/cars/{carId}/categories/{id}.
///
/// The 6 built-in categories are not stored: see BuiltInCategories.
/// A part or repair in this category holds [id] in its `category` field.
class Category {
  const Category({required this.id, required this.name});

  final String id;

  /// The user's own name for it. Shown as is, never translated.
  final String name;

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(id: id, name: map['name'] as String);
  }

  Map<String, dynamic> toMap() {
    return {'name': name};
  }

  Category copyWith({String? id, String? name}) {
    return Category(id: id ?? this.id, name: name ?? this.name);
  }
}
