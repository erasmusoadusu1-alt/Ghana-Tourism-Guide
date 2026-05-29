import 'package:tourism_guid/domain/entities/place.dart';
import 'package:tourism_guid/domain/repositories/place_repository.dart';
import '../datasources/firebase_place_datasource.dart';
import '../datasources/local_place_cache.dart';
import '../models/place_model.dart';

class PlaceRepositoryImpl implements PlaceRepository {
  final FirebasePlaceDatasource _firebaseDatasource;
  final LocalPlaceCacheDatasource _localCache;

  PlaceRepositoryImpl(
    this._firebaseDatasource,
    this._localCache,
  );

  @override
  Future<List<Place>> getAllPlaces() async {
    // --- TEMPORARILY BYPASSING FIREBASE ---
    // We are forcing the app to read your local cache so you can see all 40 places!
    /*
    try {
      // Try to get from Firebase first
      final firebasePlaces = await _firebaseDatasource.getAllPlaces();
      if (firebasePlaces.isNotEmpty) {
        // Cache if we got results
        await _localCache.cachePlaces(firebasePlaces);
        return firebasePlaces;
      }
    } catch (e) {
      // Fall back to cache on error
    }
    */

    // Force get from cache
    return await _localCache.getCachedPlaces();
  }

  @override
  Future<Place?> getPlaceById(String id) async {
    try {
      return await _firebaseDatasource.getPlaceById(id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Place>> searchPlaces(String query) async {
    // BYPASS FIREBASE: Force local cache search
    final cachedPlaces = await _localCache.getCachedPlaces();
    return cachedPlaces
        .where((place) =>
            place.name.toLowerCase().contains(query.toLowerCase()) ||
            place.description.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<List<Place>> getPlacesByCategory(String category) async {
    // BYPASS FIREBASE: Force local cache filtering
    final cachedPlaces = await _localCache.getCachedPlaces();
    return cachedPlaces
        .where((place) =>
            place.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  @override
  Future<void> cachePlaces(List<Place> places) async {
    final placeModels = places.map((p) {
      if (p is PlaceModel) {
        return p;
      }
      return PlaceModel(
        id: p.id,
        name: p.name,
        description: p.description,
        imageUrl: p.imageUrl,
        galleryImages: p.galleryImages,
        location: p.location,
        latitude: p.latitude,
        longitude: p.longitude,
        rating: p.rating,
        reviewCount: p.reviewCount,
        category: p.category,
        bookingInfo: p.bookingInfo,
        amenities: p.amenities,
        contactInfo: p.contactInfo,
        website: p.website,
        openingHours: p.openingHours,
      );
    }).toList();
    await _localCache.cachePlaces(placeModels);
  }
}