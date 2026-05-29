import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/place_card.dart';
import '../providers/place_provider.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _categories = [
    'All',
    'Historical',
    'Nature',
    'Wildlife',
    'Beach',
    'Cultural'
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
      context.read<PlaceProvider>().loadPlaces();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        elevation: 0,
        automaticallyImplyLeading: false, 
        title: const Text(
          'Ghana Tourism Guide',
          style: TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchScreen(),
                ),
              );
            },
          ),
          // --- NEW: NOTIFICATION BELL ICON ---
          IconButton(
            icon: const Icon(Icons.notifications_active, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications-history');
            },
          ),
        ],
      ),
      
      // --- CHAT GTG FLOATING ACTION BUTTON ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/ai-assistant');
        },
        label: const Text('Chat GTG', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.auto_awesome),
        backgroundColor: isDark ? Colors.green.shade700 : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),

      body: Consumer<PlaceProvider>(
        builder: (context, placeProvider, _) {
          if (placeProvider.isLoading && placeProvider.allPlaces.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: isDark ? Colors.greenAccent : AppColors.primaryGreen),
            );
          }

          if (placeProvider.error != null) {
            return Center(
              child: Text('Error: ${placeProvider.error}', style: const TextStyle(color: Colors.red)),
            );
          }

          return Column(
            children: [
              // 1. Welcome Section with Integrated AI Call-to-Action
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF121212) : const Color(0xFFEFF5F1), 
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                        child: Image.asset(
                          'assets/images/home_header.png', 
                          fit: BoxFit.fill,
                          color: isDark ? Colors.black.withValues(alpha: 0.65) : Colors.white.withValues(alpha: 0.25), 
                          colorBlendMode: isDark ? BlendMode.darken : BlendMode.lighten,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Ghana!',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Discover the beauty and heritage of Ghana \nmost amazing destinations.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : AppColors.primaryGreen.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Categories List
              Container(
                height: 50,
                margin: const EdgeInsets.symmetric(vertical: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = category == placeProvider.selectedCategory;

                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(
                          category,
                          style: TextStyle(
                            color: isSelected 
                                ? Colors.white 
                                : (isDark ? Colors.white70 : AppColors.textGrey),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: isDark ? Colors.green.shade800 : AppColors.primaryGreen,
                        backgroundColor: Theme.of(context).cardColor,
                        showCheckmark: false,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected 
                                ? (isDark ? Colors.greenAccent : AppColors.primaryGreen) 
                                : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                          ),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            placeProvider.filterByCategory(category);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

              // 3. Section Title
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 16, bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.stars, color: isDark ? Colors.greenAccent : Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${placeProvider.selectedCategory == "All" ? "Top" : placeProvider.selectedCategory} Sites',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Destinations
              Expanded(
                child: placeProvider.filteredPlaces.isEmpty
                    ? _buildEmptyState(isDark, placeProvider.selectedCategory)
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: placeProvider.filteredPlaces.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: PlaceCard(place: placeProvider.filteredPlaces[index]),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, String category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: isDark ? Colors.grey[800] : Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No $category sites found.',
            style: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}