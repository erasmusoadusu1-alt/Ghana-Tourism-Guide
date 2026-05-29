import '../models/place_model.dart';

abstract class LocalPlaceCacheDatasource {
  Future<List<PlaceModel>> getCachedPlaces();
  Future<void> cachePlaces(List<PlaceModel> places);
  Future<void> clearCache();
  Future<bool> isCacheValid();
}
