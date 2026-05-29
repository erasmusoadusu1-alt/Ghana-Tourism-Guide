class Review {
  final String id;
  final String userId;
  final String userName;
  final String placeId;
  final double rating;
  final String comment;
  final DateTime date;
  final List<String> images;
  final bool isPublic; // <-- THE PRIVACY STAMP

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.placeId,
    required this.rating,
    required this.comment,
    required this.date,
    this.images = const [],
    this.isPublic = true, 
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      placeId: json['placeId'],
      rating: json['rating'].toDouble(),
      comment: json['comment'],
      date: DateTime.parse(json['date']),
      images: List<String>.from(json['images'] ?? []),
      isPublic: json['isPublic'] ?? true, 
    );
  }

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
      'isPublic': isPublic, 
    };
  }
}