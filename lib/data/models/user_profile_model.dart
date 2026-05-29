import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  UserProfileModel({
    required super.id,
    required super.email,
    required super.name,
    super.profileImageUrl,
    super.favoritePlaces,
    super.visitedPlaces,
    required super.createdAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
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
}
