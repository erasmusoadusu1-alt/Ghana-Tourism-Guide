import '../local_place_cache.dart';
import '../../models/place_model.dart';

class LocalPlaceCacheImpl implements LocalPlaceCacheDatasource {
  List<PlaceModel> _cachedPlaces = [];
  DateTime? _cacheTime;
  static const Duration _cacheValidityDuration = Duration(hours: 24);

  @override
  Future<List<PlaceModel>> getCachedPlaces() async {
    // Returns whatever was downloaded from Firebase and saved locally!
    return _cachedPlaces;
  }

  @override
  Future<void> cachePlaces(List<PlaceModel> places) async {
    _cachedPlaces = places;
    _cacheTime = DateTime.now();
  }

  @override
  Future<void> clearCache() async {
    _cachedPlaces = [];
    _cacheTime = null;
  }

  @override
  Future<bool> isCacheValid() async {
    if (_cacheTime == null) return false;
    final now = DateTime.now();
    return now.difference(_cacheTime!).compareTo(_cacheValidityDuration) < 0;
  }
}