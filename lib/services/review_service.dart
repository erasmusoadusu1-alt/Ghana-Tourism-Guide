import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tourism_guid/domain/entities/review.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get reviews for a specific place
  Stream<List<Review>> getReviewsForPlace(String placeId) {
    return _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromJson(doc.data())).toList());
  }

  // Add a new review
  Future<void> addReview(Review review) async {
    await _firestore.collection('reviews').doc(review.id).set(review.toJson());
  }

  // Update a review
  Future<void> updateReview(String reviewId, Map<String, dynamic> updates) async {
    await _firestore.collection('reviews').doc(reviewId).update(updates);
  }

  // Delete a review
  Future<void> deleteReview(String reviewId) async {
    await _firestore.collection('reviews').doc(reviewId).delete();
  }

  // Get average rating for a place
  Future<double> getAverageRating(String placeId) async {
    final reviews = await _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .get();

    if (reviews.docs.isEmpty) return 0.0;

    final totalRating = reviews.docs
        .map((doc) => doc.data()['rating'] as double)
        .reduce((a, b) => a + b);

    return totalRating / reviews.docs.length;
  }

  // Get review count for a place
  Future<int> getReviewCount(String placeId) async {
    final reviews = await _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .get();

    return reviews.docs.length;
  }
}