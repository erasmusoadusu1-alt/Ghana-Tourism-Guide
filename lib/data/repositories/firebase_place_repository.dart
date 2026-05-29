import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/place.dart'; 
import '../../domain/repositories/place_repository.dart';

class FirebasePlaceRepository implements PlaceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. GET ALL PLACES
  @override
  Future<List<Place>> getAllPlaces() async {
    try {
      final snapshot = await _firestore.collection('places').get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        
        // Safely combine pricing and booking URL into the bookingInfo map
        Map<String, dynamic> combinedBookingInfo = {
          'url': data['bookingUrl'] ?? '',
          'pricing': data['pricing'] ?? {},
        };

        return Place(
          id: doc.id,
          name: data['title'] ?? 'Unknown Place',             // Translated from 'title'
          description: data['description'] ?? '',
          imageUrl: data['coverImageUrl'] ?? '',              // Translated from 'coverImageUrl'
          galleryImages: List<String>.from(data['galleryImageUrls'] ?? []),
          location: data['location'] ?? 'Ghana',
          latitude: (data['latitude'] ?? 0.0).toDouble(),
          longitude: (data['longitude'] ?? 0.0).toDouble(),
          rating: (data['rating'] ?? 0.0).toDouble(),
          reviewCount: data['reviewCount'] ?? 0,
          category: data['category'] ?? 'Nature',
          bookingInfo: combinedBookingInfo,                   // Using the combined map
          amenities: List<String>.from(data['amenities'] ?? []),
          contactInfo: data['phone'] ?? '',                   // Translated from 'phone'
          website: data['website'] ?? '',
          openingHours: Map<String, String>.from(data['openingHours'] ?? {}),
        );
      }).toList();
      
    } catch (e) {
      throw Exception('Failed to load places from database: $e');
    }
  }

  // 2. GET PLACE BY ID
  @override
  Future<Place?> getPlaceById(String id) async {
    try {
      final doc = await _firestore.collection('places').doc(id).get();
      if (!doc.exists) return null;
      
      final data = doc.data()!;
      
      Map<String, dynamic> combinedBookingInfo = {
        'url': data['bookingUrl'] ?? '',
        'pricing': data['pricing'] ?? {},
      };

      return Place(
        id: doc.id,
        name: data['title'] ?? 'Unknown Place',
        description: data['description'] ?? '',
        imageUrl: data['coverImageUrl'] ?? '',
        galleryImages: List<String>.from(data['galleryImageUrls'] ?? []),
        location: data['location'] ?? 'Ghana',
        latitude: (data['latitude'] ?? 0.0).toDouble(),
        longitude: (data['longitude'] ?? 0.0).toDouble(),
        rating: (data['rating'] ?? 0.0).toDouble(),
        reviewCount: data['reviewCount'] ?? 0,
        category: data['category'] ?? 'Nature',
        bookingInfo: combinedBookingInfo,
        amenities: List<String>.from(data['amenities'] ?? []),
        contactInfo: data['phone'] ?? '',
        website: data['website'] ?? '',
        openingHours: Map<String, String>.from(data['openingHours'] ?? {}),
      );
    } catch (e) {
      throw Exception('Failed to get place: $e');
    }
  }

  // 3. SEARCH PLACES
  @override
  Future<List<Place>> searchPlaces(String query) async {
    final allPlaces = await getAllPlaces();
    final lowerQuery = query.toLowerCase();
    
    return allPlaces.where((place) {
      return place.name.toLowerCase().contains(lowerQuery) || 
             place.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // 4. GET PLACES BY CATEGORY
  @override
  Future<List<Place>> getPlacesByCategory(String category) async {
    final allPlaces = await getAllPlaces();
    if (category == 'All') return allPlaces;
    
    return allPlaces.where((place) => 
      place.category.toLowerCase() == category.toLowerCase()
    ).toList();
  }

  // 5. CACHE PLACES (Required by your interface)
  @override
  Future<void> cachePlaces(List<Place> places) async {
    // We are pulling live from Firebase, so we just return an empty future here
    // to satisfy the contract without breaking your clean architecture.
    return Future.value(); 
  }
}