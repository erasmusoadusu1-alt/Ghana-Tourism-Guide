import 'package:flutter/material.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _userRepository;

  UserProfile? _profile;
  bool _isLoading = false;
  String? _error;

  UserProvider(this._userRepository);

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<String> get favoritePlaces => _profile?.favoritePlaces ?? [];
  List<String> get visitedPlaces => _profile?.visitedPlaces ?? [];

  Future<void> loadUserProfile(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _userRepository.getUserProfile(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    try {
      await _userRepository.updateUserProfile(profile);
      _profile = profile;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addFavoritePlace(String userId, String placeId) async {
    try {
      await _userRepository.addFavoritePlace(userId, placeId);
      if (_profile != null) {
        final updatedFavorites = List<String>.from(_profile!.favoritePlaces);
        if (!updatedFavorites.contains(placeId)) {
          updatedFavorites.add(placeId);
        }
        _profile = _profile!.copyWith(favoritePlaces: updatedFavorites);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeFavoritePlace(String userId, String placeId) async {
    try {
      await _userRepository.removeFavoritePlace(userId, placeId);
      if (_profile != null) {
        final updatedFavorites = List<String>.from(_profile!.favoritePlaces);
        updatedFavorites.remove(placeId);
        _profile = _profile!.copyWith(favoritePlaces: updatedFavorites);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> markPlaceVisited(String userId, String placeId) async {
    try {
      await _userRepository.markPlaceVisited(userId, placeId);
      if (_profile != null) {
        final updatedVisited = List<String>.from(_profile!.visitedPlaces);
        if (!updatedVisited.contains(placeId)) {
          updatedVisited.add(placeId);
        }
        _profile = _profile!.copyWith(visitedPlaces: updatedVisited);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
