import '../entities/review.dart';

abstract class ReviewRepository {
  Stream<List<Review>> getReviewsForPlace(String placeId);
  
  // --- NEW: The missing method we needed! ---
  Stream<List<Review>> getUserReviews(String userId);

  Future<void> addReview(Review review);
  Future<void> updateReview(Review review);
  Future<void> deleteReview(String reviewId);
  Future<double> getAverageRating(String placeId);
  Future<int> getReviewCount(String placeId);
}