import '../entities/user_profile.dart';

abstract class UserRepository {
  Future<UserProfile?> getUserProfile(String userId);
  Future<void> updateUserProfile(UserProfile profile);
  Future<void> addFavoritePlace(String userId, String placeId);
  Future<void> removeFavoritePlace(String userId, String placeId);
  Future<void> markPlaceVisited(String userId, String placeId);
}
