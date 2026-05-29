import '../../domain/entities/place.dart';

class PlaceModel extends Place {
  PlaceModel({
    required super.id,
    required super.name,
    required super.description,
    required super.imageUrl,
    required super.galleryImages,
    required super.location,
    required super.latitude,
    required super.longitude,
    required super.rating,
    required super.reviewCount,
    required super.category,
    required super.bookingInfo,
    required super.amenities,
    required super.contactInfo,
    required super.website,
    required super.openingHours,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    return PlaceModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      galleryImages: List<String>.from(json['galleryImages'] ?? []),
      location: json['location'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      category: json['category'] ?? 'general',
      bookingInfo: json['bookingInfo'] ?? {},
      amenities: List<String>.from(json['amenities'] ?? []),
      contactInfo: json['contactInfo'] ?? '',
      website: json['website'] ?? '',
      openingHours: Map<String, String>.from(json['openingHours'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'reviewCount': reviewCount,
      'category': category,
      'bookingInfo': bookingInfo,
      'amenities': amenities,
      'contactInfo': contactInfo,
      'website': website,
      'openingHours': openingHours,
    };
  }
}
