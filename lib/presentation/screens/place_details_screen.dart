import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/place.dart';
import '../providers/review_provider.dart';
import '../providers/favorite_provider.dart'; // <-- 1. ADDED FAVORITE PROVIDER
import '../widgets/review_card.dart';
import '../widgets/add_review_dialog.dart';
import 'map_screen.dart';
import '../../theme/app_colors.dart'; 

class PlaceDetailsScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailsScreen({super.key, required this.place});

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  int _currentImageIndex = 0;
  // Removed local _isFavorited state. The Provider handles this now!

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().loadReviewsForPlace(widget.place.id);
    });
  }

  // --- REWIRED TOGGLE FUNCTION ---
  Future<void> _toggleFavorite(bool currentlyFavorited) async {
    // Tell the central Provider to do the heavy lifting
    await context.read<FavoriteProvider>().toggleFavorite(widget.place.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // We flip the logic here because the state just changed
        content: Text(!currentlyFavorited ? 'Added to Favorites!' : 'Removed from Favorites'),
        backgroundColor: Theme.of(context).brightness == Brightness.dark 
            ? Colors.green.shade900 
            : AppColors.primaryGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    try {
      if (urlString.isEmpty) {
        _showErrorSnackBar('URL is empty');
        return;
      }

      final uri = Uri.tryParse(urlString);
      if (uri == null) {
        _showErrorSnackBar('Invalid URL format');
        return;
      }

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackBar('Could not launch URL');
      }
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // --- ASK THE PROVIDER FOR THE CURRENT STATE ---
    final isFavorited = context.watch<FavoriteProvider>().isFavorite(place.id);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          place.name,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorited ? Icons.favorite : Icons.favorite_border,
              color: isFavorited ? Colors.redAccent : Colors.white,
            ),
            onPressed: () => _toggleFavorite(isFavorited),
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MapScreen(selectedPlace: place),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- IMAGE GALLERY ---
            if (place.galleryImages.isNotEmpty)
              SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: place.galleryImages.length,
                      onPageChanged: (index) {
                        setState(() => _currentImageIndex = index);
                      },
                      itemBuilder: (context, index) {
                        return CachedNetworkImage(
                          imageUrl: place.galleryImages[index],
                          fit: BoxFit.fill,
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(
                              color: isDark ? Colors.greenAccent : AppColors.primaryGreen
                            )
                          ),
                          errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          place.galleryImages.length,
                          (index) => Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentImageIndex == index ? Colors.white : Colors.white54,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name, 
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // --- LOCATION ---
                  Row(
                    children: [
                      Icon(
                        Icons.location_on, 
                        color: isDark ? Colors.greenAccent : AppColors.primaryGreen, 
                        size: 20
                      ),
                      const SizedBox(width: 4),
                      Text(
                        place.location, 
                        style: TextStyle(
                          color: isDark ? Colors.greenAccent : AppColors.primaryGreen, 
                          fontSize: 16,
                          fontWeight: FontWeight.w600, 
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // --- LIVE STAR RATING ---
                  Consumer<ReviewProvider>(
                    builder: (context, provider, child) {
                      final average = provider.currentAverage;
                      final count = provider.reviews.length;
                      
                      return Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '${average.toStringAsFixed(1)} ($count ${count == 1 ? 'review' : 'reviews'})',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- DYNAMIC PRICING SECTION ---
                  if (place.bookingInfo['pricing'] != null && (place.bookingInfo['pricing'] as Map).isNotEmpty) ...[
                    Text(
                      'Entry Fees', 
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...(place.bookingInfo['pricing'] as Map<String, dynamic>).entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key, style: TextStyle(fontSize: 15, color: isDark ? Colors.white70 : Colors.black87)),
                            Text(
                              entry.value.toString().contains('GH₵') 
                                  ? entry.value.toString() 
                                  : 'GH₵ ${entry.value}', 
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],
                  
                  // --- ABOUT SECTION ---
                  Text(
                    'About', 
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    place.description,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.5,
                      fontSize: 15,
                    ),
                  ),

                  // --- AMENITIES ---
                  if (place.amenities.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Amenities', 
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: place.amenities.map((amenity) {
                        return Chip(
                          label: Text(
                            amenity,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13),
                          ),
                          backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        );
                      }).toList(),
                    ),
                  ],

                  // --- OPENING HOURS ---
                  if (place.openingHours.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Opening Hours', 
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[900] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                      ),
                      child: Column(
                        children: place.openingHours.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key, 
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600, 
                                    color: isDark ? Colors.white70 : Colors.black87
                                  )
                                ),
                                Text(
                                  entry.value, 
                                  style: TextStyle(
                                    color: isDark ? Colors.white54 : Colors.black54
                                  )
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // --- CONTACT SECTION ---
                  if (place.website.isNotEmpty || place.contactInfo.isNotEmpty) ...[
                    Text(
                      'Contact Information', 
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    if (place.contactInfo.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            Icon(Icons.phone, color: isDark ? Colors.lightBlueAccent : Colors.blue),
                            const SizedBox(width: 8),
                            Text(
                              place.contactInfo,
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (place.website.isNotEmpty)
                      InkWell(
                        onTap: () => _launchUrl(place.website),
                        child: Row(
                          children: [
                            Icon(Icons.language, color: isDark ? Colors.lightBlueAccent : Colors.blue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                place.website,
                                style: TextStyle(
                                  color: isDark ? Colors.lightBlueAccent : Colors.blue, 
                                  decoration: TextDecoration.underline,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],

                  // --- BOOKING SECTION ---
                  if (place.bookingInfo['url'] != null && place.bookingInfo['url'].toString().isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 55, 
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.green.shade700 : AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final url = place.bookingInfo['url'].toString();
                          _launchUrl(url);
                        },
                        child: const Text('Book Visit Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // --- REVIEWS HEADER ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reviews', 
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (context) => AddReviewDialog(placeId: place.id),
                        ),
                        child: Text(
                          'Add Review',
                          style: TextStyle(color: isDark ? Colors.greenAccent : AppColors.primaryGreen),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // REVIEW LIST
                  _buildReviewList(place.id, isDark),
                  const SizedBox(height: 40), 
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewList(String placeId, bool isDark) {
    return Consumer<ReviewProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: isDark ? Colors.greenAccent : AppColors.primaryGreen),
          );
        }
        
        final reviews = provider.reviews;
        if (reviews.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              'No reviews yet. Be the first to review!',
              style: TextStyle(color: isDark ? Colors.white54 : Colors.grey[600], fontStyle: FontStyle.italic),
            ),
          );
        }
        
        return Column(
          children: reviews.map((r) => ReviewCard(review: r)).toList(),
        );
      },
    );
  }
}