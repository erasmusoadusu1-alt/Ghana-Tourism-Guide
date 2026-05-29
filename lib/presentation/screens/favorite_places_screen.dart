import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import '../../domain/entities/place.dart';
import '../../theme/app_colors.dart';
import '../providers/favorite_provider.dart'; 
import '../providers/place_provider.dart'; 
import 'place_details_screen.dart';

class FavoritePlacesScreen extends StatelessWidget {
  const FavoritePlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // 1. Grab everything from the Providers
    final placeProvider = context.watch<PlaceProvider>();
    final allPlaces = placeProvider.allPlaces;
    final favoriteProvider = context.watch<FavoriteProvider>();
    
    // 2. Filter the lists
    final favoritePlaces = allPlaces.where(
      (place) => favoriteProvider.isFavorite(place.id)
    ).toList(); 

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Your Favorite Places', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: favoritePlaces.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: isDark ? Colors.grey[700] : Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the heart icon on any place\nto save it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 40),
                  
                  // --- 🔴 THE DIAGNOSTIC TOOL ---
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8)
                    ),
                    child: Text(
                      'System Check:\nTotal Places in Memory: ${allPlaces.length}\nSaved Heart IDs: ${favoriteProvider.favoriteIds.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // ------------------------------
                  
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favoritePlaces.length,
              itemBuilder: (context, index) {
                final place = favoritePlaces[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildHorizontalPlaceCard(context, place, isDark),
                );
              },
            ),
    );
  }

  // Matches the sleek horizontal design from your Search Screen perfectly
  Widget _buildHorizontalPlaceCard(BuildContext context, Place place, bool isDark) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlaceDetailsScreen(place: place),
          ),
        );
      },
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Image.network(
                place.imageUrl,
                width: 110,
                height: 110,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 110,
                  height: 110,
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      place.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on, color: isDark ? Colors.greenAccent : AppColors.primaryGreen, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            place.location,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      place.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Icon(Icons.arrow_forward_ios, size: 16, color: isDark ? Colors.grey[500] : Colors.grey[800]),
            ),
          ],
        ),
      ),
    );
  }
}