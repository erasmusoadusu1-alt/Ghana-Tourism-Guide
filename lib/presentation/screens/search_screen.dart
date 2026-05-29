import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/place.dart';
import '../providers/place_provider.dart';
import '../../theme/app_colors.dart';
import 'place_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Place> _filteredPlaces = [];
  String _query = '';
  String _selectedCategory = 'All'; // Keeps track of the active chip

  // The categories to display in the chips
  final List<String> _categories = ['All', 'Nature', 'Historical', 'Wildlife', 'Beach', 'Cultural'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    
    // Load all places from the provider immediately when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _filteredPlaces = context.read<PlaceProvider>().allPlaces;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _filterPlaces();
  }

  // Called when a category chip is tapped
  void _setCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterPlaces();
  }

  // Master filter function that combines Search Text + Selected Category
  void _filterPlaces() {
    setState(() {
      _query = _searchController.text.toLowerCase().trim();
      final allPlaces = context.read<PlaceProvider>().allPlaces;
      
      _filteredPlaces = allPlaces.where((place) {
        // 1. Check if it matches the selected category
        final matchesCategory = _selectedCategory == 'All' || 
                                place.category.toLowerCase() == _selectedCategory.toLowerCase();
        
        // 2. Check if it matches the search text
        final matchesSearch = _query.isEmpty || 
                              place.name.toLowerCase().contains(_query) ||
                              place.location.toLowerCase().contains(_query) ||
                              place.category.toLowerCase().contains(_query) ||
                              place.description.toLowerCase().contains(_query);
                              
        // Must match BOTH conditions to be shown
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Search Places', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: isDark ? Colors.black : const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // --- NEW IMAGE HEADER & OVERLAPPING SEARCH BAR ---
          Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. The Background Image
              Container(
                width: double.infinity,
                height: 160,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/home_header.png'),
                    fit: BoxFit.cover, 
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Discover Amazing Places',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1B5E20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.7, 
                        child: Text(
                          'Find the best natural wonders, historical sites and beautiful destinations in Ghana.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // 2. The Overlapping Search Bar
              Positioned(
                bottom: -25, // Pulls the search bar down over the edge of the image
                left: 16,
                right: 16,
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: 'Search for places...',
                      hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                              onPressed: () {
                                _searchController.clear();
                                FocusScope.of(context).unfocus(); 
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 40), // Space to push content down below the overlapping search bar

          // --- HORIZONTAL CATEGORY CHIPS ---
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () => _setCategory(category),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(8), 
                        border: Border.all(
                          color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected 
                              ? Colors.white 
                              : (isDark ? Colors.grey[300] : Colors.grey[700]),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),
          
          // --- RESULT COUNT & SECTION TITLE ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco, color: AppColors.primaryGreen, size: 20), // Added the Leaf Icon!
                    const SizedBox(width: 8),
                    Text(
                      'Popular Places',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white : Colors.black87),
                    ),
                  ],
                ),
                Text(
                  '${_filteredPlaces.length} places found',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.greenAccent : AppColors.primaryGreen),
                ),
              ],
            ),
          ),

          // --- LIST OF RESULTS ---
          Expanded(
            child: _filteredPlaces.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: isDark ? Colors.grey[700] : Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No places found',
                          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _filteredPlaces.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildHorizontalPlaceCard(context, _filteredPlaces[index], isDark),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // --- HORIZONTAL CARD DESIGN ---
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
                fit: BoxFit.fill, // Using FILL as requested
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