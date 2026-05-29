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
  final String category;
  final Map<String, dynamic> bookingInfo;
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Place &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
