import 'package:flutter/material.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/place_repository.dart';

class PlaceProvider extends ChangeNotifier {
  final PlaceRepository _placeRepository;

  List<Place> _allPlaces = [];
  List<Place> _filteredPlaces = [];
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'All';

  PlaceProvider(this._placeRepository);

  List<Place> get allPlaces => _allPlaces;
  List<Place> get filteredPlaces => _filteredPlaces;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;

  Future<void> loadPlaces() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allPlaces = await _placeRepository.getAllPlaces();
      _filteredPlaces = _allPlaces;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    if (category == 'All') {
      _filteredPlaces = _allPlaces;
    } else {
      _filteredPlaces = _allPlaces
          .where((place) =>
              place.category.toLowerCase() == category.toLowerCase())
          .toList();
    }
    notifyListeners();
  }

  Future<void> searchPlaces(String query) async {
    if (query.isEmpty) {
      _filteredPlaces = _allPlaces;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _filteredPlaces = await _placeRepository.searchPlaces(query);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Place?> getPlaceById(String id) async {
    try {
      return await _placeRepository.getPlaceById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}