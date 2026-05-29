class UserProfile {
  final String id;
  final String email;
  final String name;
  final String? profileImageUrl;
  final List<String> favoritePlaces;
  final List<String> visitedPlaces;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.name,
    this.profileImageUrl,
    this.favoritePlaces = const [],
    this.visitedPlaces = const [],
    required this.createdAt,
  });

  UserProfile copyWith({
    String? id,
    String? email,
    String? name,
    String? profileImageUrl,
    List<String>? favoritePlaces,
    List<String>? visitedPlaces,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      favoritePlaces: favoritePlaces ?? this.favoritePlaces,
      visitedPlaces: visitedPlaces ?? this.visitedPlaces,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
