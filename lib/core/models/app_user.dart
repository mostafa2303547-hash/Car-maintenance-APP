/// The signed-in user's profile and settings. Stored at users/{uid}.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.language = 'en',
    this.notificationsEnabled = true,
    this.selectedCarId,
  });

  /// The Firebase Auth uid.
  final String id;
  final String name;
  final String email;

  /// 'en' or 'ar'.
  final String language;
  final bool notificationsEnabled;

  /// The car shown on every screen. Null before the first car is added.
  final String? selectedCarId;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      language: map['language'] as String? ?? 'en',
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      selectedCarId: map['selectedCarId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'selectedCarId': selectedCarId,
    };
  }

  /// `selectedCarId` takes a function so it can be cleared:
  /// `user.copyWith(selectedCarId: () => null)`.
  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? language,
    bool? notificationsEnabled,
    String? Function()? selectedCarId,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      selectedCarId: selectedCarId != null
          ? selectedCarId()
          : this.selectedCarId,
    );
  }
}
