import 'package:tourism_guid/domain/entities/user_profile.dart';
import 'package:tourism_guid/domain/repositories/user_repository.dart';
import '../datasources/firebase_user_datasource.dart';
import '../models/user_profile_model.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseUserDatasource _datasource;

  UserRepositoryImpl(this._datasource);

  @override
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      return await _datasource.getUserProfile(userId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      final profileModel = UserProfileModel(
        id: profile.id,
        email: profile.email,
        name: profile.name,
        profileImageUrl: profile.profileImageUrl,
        favoritePlaces: profile.favoritePlaces,
        visitedPlaces: profile.visitedPlaces,
        createdAt: profile.createdAt,
      );
      await _datasource.updateUserProfile(profileModel);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> addFavoritePlace(String userId, String placeId) async {
    try {
      await _datasource.addFavoritePlace(userId, placeId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> removeFavoritePlace(String userId, String placeId) async {
    try {
      await _datasource.removeFavoritePlace(userId, placeId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> markPlaceVisited(String userId, String placeId) async {
    try {
      await _datasource.markPlaceVisited(userId, placeId);
    } catch (e) {
      rethrow;
    }
  }
}
