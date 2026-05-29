import '../models/user_profile_model.dart';

abstract class FirebaseUserDatasource {
  Future<UserProfileModel?> getUserProfile(String userId);
  Future<void> createUserProfile(UserProfileModel profile);
  Future<void> updateUserProfile(UserProfileModel profile);
  Future<void> addFavoritePlace(String userId, String placeId);
  Future<void> removeFavoritePlace(String userId, String placeId);
  Future<void> markPlaceVisited(String userId, String placeId);
}
