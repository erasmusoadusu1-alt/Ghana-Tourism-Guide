class Place {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> galleryImages;
  final String location;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final String category; // beach, historical, wildlife, etc.
  final Map<String, dynamic> bookingInfo; // booking details
  final List<String> amenities;
  final String contactInfo;
  final String website;
  final Map<String, String> openingHours;

  Place({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.galleryImages,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.category,
    required this.bookingInfo,
    required this.amenities,
    required this.contactInfo,
    required this.website,
    required this.openingHours,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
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