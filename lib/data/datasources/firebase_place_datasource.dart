import '../models/place_model.dart';

abstract class FirebasePlaceDatasource {
  Future<List<PlaceModel>> getAllPlaces();
  Future<PlaceModel?> getPlaceById(String id);
  Future<List<PlaceModel>> searchPlaces(String query);
  Future<List<PlaceModel>> getPlacesByCategory(String category);
}
