import '../models/review_model.dart';

abstract class FirebaseReviewDatasource {
  Stream<List<ReviewModel>> getReviewsForPlace(String placeId);
  Future<void> addReview(ReviewModel review);
  Future<void> updateReview(ReviewModel review);
  Future<void> deleteReview(String reviewId);
}
