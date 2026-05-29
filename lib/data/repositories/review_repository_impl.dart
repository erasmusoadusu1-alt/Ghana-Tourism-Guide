import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tourism_guid/domain/entities/review.dart';
import 'package:tourism_guid/domain/repositories/review_repository.dart';
import '../datasources/firebase_review_datasource.dart';
import '../models/review_model.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final FirebaseReviewDatasource _datasource;
  final FirebaseFirestore _firestore;

  ReviewRepositoryImpl(
    this._datasource, {
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  // --- NEW: Bulletproof parser to handle any data type your app throws at it ---
  ReviewModel _safeMap(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    
    // 1. Safely parse the Date (Handles Timestamp, String, or Int without crashing)
    DateTime parsedDate = DateTime.now();
    final rawDate = data['date'];
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(rawDate);
    }

    // 2. Safely parse the Rating (Handles int, double, or String)
    double parsedRating = 0.0;
    final rawRating = data['rating'];
    if (rawRating != null) {
      parsedRating = num.tryParse(rawRating.toString())?.toDouble() ?? 0.0;
    }

    return ReviewModel(
      id: doc.id,
      userId: data['userId']?.toString() ?? '',
      userName: data['userName']?.toString() ?? 'Unknown User',
      placeId: data['placeId']?.toString() ?? '',
      rating: parsedRating,
      comment: data['comment']?.toString() ?? '',
      date: parsedDate,
      images: data['images'] is Iterable ? List<String>.from(data['images']) : [],
    );
  }

  @override
  Stream<List<Review>> getReviewsForPlace(String placeId) {
    return _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_safeMap).toList());
  }

  @override
  Stream<List<Review>> getUserReviews(String userId) {
    return _firestore
        .collection('reviews')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_safeMap).toList());
  }

  @override
  Future<void> addReview(Review review) async {
    final reviewModel = ReviewModel(
      id: review.id,
      userId: review.userId,
      userName: review.userName,
      placeId: review.placeId,
      rating: review.rating,
      comment: review.comment,
      date: review.date,
      images: review.images,
    );
    await _datasource.addReview(reviewModel);
  }

  @override
  Future<void> updateReview(Review review) async {
    final reviewModel = ReviewModel(
      id: review.id,
      userId: review.userId,
      userName: review.userName,
      placeId: review.placeId,
      rating: review.rating,
      comment: review.comment,
      date: review.date,
      images: review.images,
    );
    await _datasource.updateReview(reviewModel);
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    await _datasource.deleteReview(reviewId);
  }

  @override
  Future<double> getAverageRating(String placeId) async {
    final reviews = await _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .get();

    if (reviews.docs.isEmpty) return 0.0;

    final totalRating = reviews.docs
        .map((doc) => num.tryParse(doc.data()['rating'].toString())?.toDouble() ?? 0.0)
        .reduce((a, b) => a + b);

    return totalRating / reviews.docs.length;
  }

  @override
  Future<int> getReviewCount(String placeId) async {
    final reviews = await _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .get();

    return reviews.docs.length;
  }
}