import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
// --- THE FIX: Absolute Import Path ---
import 'package:tourism_guid/domain/entities/review.dart'; 
import '../../domain/repositories/review_repository.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _reviewRepository;

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _error;

  ReviewProvider(this._reviewRepository);

  List<Review> get reviews => _reviews;
  
  // --- REAL-TIME MATH HELPERS ---
  double get currentAverage {
    if (_reviews.isEmpty) return 0.0;
    
    double sum = 0;
    for (var review in _reviews) {
      sum += review.rating;
    }
    return sum / _reviews.length; 
  }
  // -----------------------------------

  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadReviewsForPlace(String placeId) {
    _isLoading = true;
    
    _reviewRepository.getReviewsForPlace(placeId).listen(
      (incomingReviews) {
        // --- THE PRIVACY FILTER ---
        // Find out exactly who is holding the phone right now
        final currentUserId = FirebaseAuth.instance.currentUser?.uid;

        _reviews = incomingReviews.where((review) {
          // If it's a public review, everyone sees it. 
          // If it's private, ONLY the author sees it!
          return review.isPublic || review.userId == currentUserId;
        }).toList();

        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // --- Fetches reviews for the Profile/My Reviews screen ---
  void loadUserReviews(String userId) {
    _isLoading = true;
    notifyListeners(); 
    
    _reviewRepository.getUserReviews(userId).listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addReview(Review review) async {
    try {
      await _reviewRepository.addReview(review);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateReview(Review review) async {
    try {
      await _reviewRepository.updateReview(review);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // --- Optimistic UI removal for smooth swipe-to-delete ---
  Future<void> deleteReview(String reviewId) async {
    try {
      // 1. Remove locally first so the card disappears instantly
      _reviews.removeWhere((r) => r.id == reviewId);
      notifyListeners();

      // 2. Process the actual backend deletion
      await _reviewRepository.deleteReview(reviewId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<double> getAverageRating(String placeId) async {
    try {
      return await _reviewRepository.getAverageRating(placeId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0.0;
    }
  }

  Future<int> getReviewCount(String placeId) async {
    try {
      return await _reviewRepository.getReviewCount(placeId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0;
    }
  }
}