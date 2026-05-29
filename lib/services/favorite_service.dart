import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the currently logged-in user's ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Add a place to favorites
  Future<void> addFavorite(String placeId) async {
    if (currentUserId == null) return;
    
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('favorites')
        .doc(placeId)
        .set({'addedAt': FieldValue.serverTimestamp()}); // Save when they liked it
  }

  // Remove a place from favorites
  Future<void> removeFavorite(String placeId) async {
     if (currentUserId == null) return;
     
     await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('favorites')
        .doc(placeId)
        .delete();
  }

  // Real-time stream of the user's favorite place IDs
  Stream<List<String>> getFavoritePlaceIds() {
     if (currentUserId == null) return Stream.value([]);
     
     return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }
}