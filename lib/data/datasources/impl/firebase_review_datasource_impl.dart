import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/review_model.dart';
import '../firebase_review_datasource.dart';

class FirebaseReviewDatasourceImpl implements FirebaseReviewDatasource {
  final FirebaseFirestore _firestore;

  FirebaseReviewDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<ReviewModel>> getReviewsForPlace(String placeId) {
    return _firestore
        .collection('reviews')
        .where('placeId', isEqualTo: placeId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  @override
  Future<void> addReview(ReviewModel review) async {
    await _firestore
        .collection('reviews')
        .doc(review.id)
        .set(review.toJson());
  }

  @override
  Future<void> updateReview(ReviewModel review) async {
    await _firestore
        .collection('reviews')
        .doc(review.id)
        .update(review.toJson());
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    await _firestore.collection('reviews').doc(reviewId).delete();
  }
}
