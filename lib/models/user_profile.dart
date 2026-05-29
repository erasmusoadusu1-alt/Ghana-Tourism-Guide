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

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      profileImageUrl: json['profileImageUrl'],
      favoritePlaces: List<String>.from(json['favoritePlaces'] ?? []),
      visitedPlaces: List<String>.from(json['visitedPlaces'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'favoritePlaces': favoritePlaces,
      'visitedPlaces': visitedPlaces,
      'createdAt': createdAt.toIso8601String(),
    };
  }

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
}