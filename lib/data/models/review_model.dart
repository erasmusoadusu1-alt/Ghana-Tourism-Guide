import '../../domain/entities/review.dart';

class ReviewModel extends Review {
  ReviewModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.placeId,
    required super.rating,
    required super.comment,
    required super.date,
    super.images,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      placeId: json['placeId'],
      rating: json['rating'].toDouble(),
      comment: json['comment'],
      date: DateTime.parse(json['date']),
      images: List<String>.from(json['images'] ?? []),
    );
  }
  
  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'placeId': placeId,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
      'images': images,
    };
  }
}
