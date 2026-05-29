import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- ADDED FOR CLOUD STORAGE
import 'package:firebase_auth/firebase_auth.dart'; // <-- ADDED FOR USER CHECK
import '../../domain/entities/place.dart';

class FavoriteProvider with ChangeNotifier {
  final List<String> _favoriteIds = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<String> get favoriteIds => _favoriteIds;

  FavoriteProvider() {
    loadFavorites();
    
    // Listen for auth changes. If a guest signs in later, instantly pull their cloud favorites!
    FirebaseAuth.instance.userChanges().listen((User? user) {
      loadFavorites();
    });
  }

  // --- 1. SMART LOAD LOGIC (LOCAL + CLOUD) ---
  Future<void> loadFavorites() async {
    _favoriteIds.clear();

    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // USER IS LOGGED IN: Pull from Firebase Firestore
      try {
        final doc = await _firestore.collection('favorites').doc(currentUser.uid).get();
        if (doc.exists && doc.data() != null) {
          final List<dynamic> cloudIds = doc.data()!['placeIds'] ?? [];
          _favoriteIds.addAll(cloudIds.map((id) => id.toString()));
        }
      } catch (e) {
        debugPrint('Error loading cloud favorites: $e');
      }
    } else {
      // USER IS A GUEST: Fallback safely to phone memory
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (String key in keys) {
        if (key.startsWith('favorite_') && prefs.getBool(key) == true) {
          _favoriteIds.add(key.replaceFirst('favorite_', ''));
        }
      }
    }

    notifyListeners(); // Updates the UI instantly
  }

  bool isFavorite(String placeId) {
    return _favoriteIds.contains(placeId);
  }

  // --- 2. SMART SAVE LOGIC (LOCAL + CLOUD TABS) ---
  Future<void> toggleFavorite(String placeId) async {
    bool isFav = isFavorite(placeId);
    
    // Step 1: Update the instant runtime list for smooth UI animation
    if (isFav) {
      _favoriteIds.remove(placeId);
    } else {
      _favoriteIds.add(placeId);
    }
    notifyListeners();

    // Step 2: Save to local SharedPreferences as a fast offline backup
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('favorite_$placeId', !isFav);

    // Step 3: If logged in, sync the update directly to Firestore cloud database
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        await _firestore.collection('favorites').doc(currentUser.uid).set({
          'placeIds': _favoriteIds,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Error syncing favorite to Firestore: $e');
      }
    }
  }

  // --- 3. RECOMMENDATION ALGORITHM (Untouched & Fully Functional) ---
  List<Place> getRecommendedPlaces(List<Place> allLivePlaces) {
    if (_favoriteIds.isEmpty || allLivePlaces.isEmpty) return [];

    final myFavs = allLivePlaces.where((p) => _favoriteIds.contains(p.id)).toList();
    if (myFavs.isEmpty) return [];

    Map<String, int> categoryCounts = {};
    for (var place in myFavs) {
      categoryCounts[place.category] = (categoryCounts[place.category] ?? 0) + 1;
    }

    String topCategory = categoryCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return allLivePlaces
        .where((place) => 
            place.category == topCategory && 
            !_favoriteIds.contains(place.id))
        .toList();
  }
}