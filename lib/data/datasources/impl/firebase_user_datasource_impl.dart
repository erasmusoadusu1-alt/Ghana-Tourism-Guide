import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_user_datasource.dart';
import '../../models/user_profile_model.dart';

class FirebaseUserDatasourceImpl implements FirebaseUserDatasource {
  final FirebaseFirestore _firestore;

  FirebaseUserDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserProfileModel?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserProfileModel.fromJson({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> createUserProfile(UserProfileModel profile) async {
    await _firestore
        .collection('users')
        .doc(profile.id)
        .set(profile.toJson());
  }

  @override
  Future<void> updateUserProfile(UserProfileModel profile) async {
    await _firestore
        .collection('users')
        .doc(profile.id)
        .update(profile.toJson());
  }

  @override
  Future<void> addFavoritePlace(String userId, String placeId) async {
    await _firestore.collection('users').doc(userId).update({
      'favoritePlaces': FieldValue.arrayUnion([placeId])
    });
  }

  @override
  Future<void> removeFavoritePlace(String userId, String placeId) async {
    await _firestore.collection('users').doc(userId).update({
      'favoritePlaces': FieldValue.arrayRemove([placeId])
    });
  }

  @override
  Future<void> markPlaceVisited(String userId, String placeId) async {
    await _firestore.collection('users').doc(userId).update({
      'visitedPlaces': FieldValue.arrayUnion([placeId])
    });
  }
}
