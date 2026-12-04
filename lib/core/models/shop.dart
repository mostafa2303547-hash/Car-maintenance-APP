/// A workshop the user saved. Stored at users/{uid}/shops/{id}.
/// No ratings, favourites or repair history.
class Shop {
  const Shop({
    required this.id,
    required this.name,
    this.mapsUrl,
    this.worksOn = const [],
  });

  final String id;
  final String name;

  /// Google Maps link, opened with url_launcher. Optional.
  final String? mapsUrl;

  /// What the shop works on: BuiltInCategories keys and the names (not ids)
  /// of custom categories from any of the user's cars. Renaming a custom
  /// category renames it here too (CategoryRepository).
  final List<String> worksOn;

  factory Shop.fromMap(String id, Map<String, dynamic> map) {
    final worksOn = map['worksOn'] as List<dynamic>? ?? const [];
    return Shop(
      id: id,
      name: map['name'] as String,
      mapsUrl: map['mapsUrl'] as String?,
      worksOn: List.unmodifiable(worksOn.cast<String>()),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'mapsUrl': mapsUrl, 'worksOn': worksOn};
  }

  /// `mapsUrl` takes a function so it can be cleared:
  /// `shop.copyWith(mapsUrl: () => null)`.
  Shop copyWith({
    String? id,
    String? name,
    String? Function()? mapsUrl,
    List<String>? worksOn,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      mapsUrl: mapsUrl != null ? mapsUrl() : this.mapsUrl,
      worksOn: worksOn ?? this.worksOn,
    );
  }
}
