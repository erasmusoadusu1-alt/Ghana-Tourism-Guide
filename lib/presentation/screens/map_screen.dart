import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart'; // <-- Added Provider
import '../../domain/entities/place.dart';
import '../../services/location_service.dart';
import '../../services/weather_service.dart';
import '../../theme/app_colors.dart';
import '../providers/place_provider.dart'; // <-- Added PlaceProvider

class MapScreen extends StatefulWidget {
  final Place? selectedPlace;

  const MapScreen({super.key, this.selectedPlace});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService(); 
  
  LatLng? _currentLocation;
  
  // LIVE WEATHER VARIABLES
  String _temperature = '--°C';
  String _weatherCondition = 'Loading...';
  String _cityName = 'Detecting...';

  // MAP LAYER VARIABLES
  String _currentMapUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // FILTER & SEARCH VARIABLES
  List<Place> _filteredPlaces = []; 
  String _searchQuery = '';
  String _selectedCategory = 'All'; 
  Place? _activePlace;

  bool _isLoading = true;
  bool _isFetchingLocation = false; 
  bool _showPlaceCard = false;

  @override
  void initState() {
    super.initState();
    _loadPlacesFromProvider();
    _initializeMap();
  }

  // --- NEW: LOAD DIRECTLY FROM YOUR EXISTING PROVIDER ---
  void _loadPlacesFromProvider() {
    // We delay this slightly so Provider doesn't complain about being called during initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final placeProvider = context.read<PlaceProvider>();
      
      // If the provider hasn't loaded places yet, tell it to load them!
      if (placeProvider.allPlaces.isEmpty) {
        placeProvider.loadPlaces();
      }

      setState(() {
        if (widget.selectedPlace != null) {
          _activePlace = widget.selectedPlace;
          _filteredPlaces = [_activePlace!]; 
          _showPlaceCard = true;
          // Move map to selected place immediately
          Future.delayed(const Duration(milliseconds: 300), () {
             _mapController.move(LatLng(_activePlace!.latitude, _activePlace!.longitude), 12.0);
          });
        } else {
          _selectedCategory = 'All'; 
          _filteredPlaces = List.from(placeProvider.allPlaces); 
        }
        _isLoading = false; 
      });
    });
  }

  // --- UPDATED SMART FILTERING LOGIC ---
  void _filterPlaces() {
    final allPlaces = context.read<PlaceProvider>().allPlaces; // Get fresh list from provider

    setState(() {
      _filteredPlaces = allPlaces.where((place) {
        bool matchesCategory = true;
        if (_selectedCategory.isNotEmpty && _selectedCategory != 'All') {
          matchesCategory = place.category.toLowerCase() == _selectedCategory.toLowerCase();
        }
        
        bool matchesSearch = true;
        if (_searchQuery.isNotEmpty) {
          matchesSearch = place.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          place.location.toLowerCase().contains(_searchQuery.toLowerCase());
        }
        
        return matchesCategory && matchesSearch;
      }).toList();

      if (_activePlace != null && !_filteredPlaces.contains(_activePlace)) {
        _showPlaceCard = false;
        _activePlace = null;
      }
    });
  }

  Future<void> _initializeMap() async {
    try {
      final location = await _locationService.getCurrentLocation();
      
      if (location != null && mounted) {
        final currentLat = location.latitude;
        final currentLon = location.longitude;

        setState(() {
          _currentLocation = LatLng(currentLat, currentLon); 
        });

        final weatherData = await _weatherService.getWeather(currentLat, currentLon);
        if (weatherData != null && mounted) {
          setState(() {
            _temperature = '${weatherData['main']['temp'].round()}°C';
            _weatherCondition = weatherData['weather'][0]['main']; 
            _cityName = weatherData['name']; 
          });
        }
        return; 
      }
      
      _setEmergencyFallback();
    } catch (e) {
      _setEmergencyFallback();
    }
  }

  void _setEmergencyFallback() {
    if (mounted) {
      setState(() {
        _currentLocation = const LatLng(5.6037, -0.1870); // Accra fallback
      });
    }
  }

  Future<void> _findMe() async {
    setState(() {
      _isFetchingLocation = true; 
    });

    try {
      final location = await _locationService.getCurrentLocation();
      
      if (location != null && mounted) {
        final newLoc = LatLng(location.latitude, location.longitude);
        setState(() {
          _currentLocation = newLoc;
        });
        _mapController.move(newLoc, 16.0); 

        final weatherData = await _weatherService.getWeather(location.latitude, location.longitude);
        if (weatherData != null && mounted) {
          setState(() {
            _temperature = '${weatherData['main']['temp'].round()}°C';
            _weatherCondition = weatherData['weather'][0]['main'];
            _cityName = weatherData['name'];
          });
        }
      }
    } catch (e) {
      debugPrint("GPS failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not detect location. Please check your browser permissions.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
        });
      }
    }
  }

  Future<void> _resetCompass() async {
    _mapController.rotate(0.0);
  }

  void _showMapLayersSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 20.0),
              child: Text(
                'Map Type', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _layerItem('Street', Icons.map, 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', isDark),
                _layerItem('Satellite', Icons.satellite, 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', isDark),
                _layerItem('Terrain', Icons.terrain, 'https://a.tile.opentopomap.org/{z}/{x}/{y}.png', isDark),
              ],
            ),
            const SizedBox(height: 10), 
          ],
        ),
      ),
    );
  }

  Widget _layerItem(String name, IconData icon, String url, bool isDark) {
    final isSelected = _currentMapUrl == url;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentMapUrl = url;
        });
        Navigator.pop(context); 
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryGreen.withValues(alpha: 0.15) : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300, 
                width: isSelected ? 2 : 1
              ),
            ),
            child: Icon(icon, color: isSelected ? AppColors.primaryGreen : (isDark ? Colors.white : Colors.black54), size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            name, 
            style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isDark ? Colors.grey[300] : Colors.black87)
          ),
        ],
      ),
    );
  }

  // --- NEW CATEGORY COLOR HELPER ---
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'historical':
        return Colors.amber; 
      case 'nature':
        return Colors.green; 
      case 'wildlife':
        return Colors.green.shade800; 
      case 'beach':
        return Colors.blue; 
      case 'cultural':
        return Colors.purple; 
      default:
        return AppColors.primaryGreen; 
    }
  }

  List<Marker> _buildMarkers() {
    List<Marker> markers = [];
    
    for (var place in _filteredPlaces) {
      final isSelected = _activePlace?.id == place.id;
      
      final markerColor = isSelected ? Colors.red : _getCategoryColor(place.category);

      markers.add(
        Marker(
          point: LatLng(place.latitude, place.longitude),
          width: isSelected ? 55 : 40,
          height: isSelected ? 55 : 40,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _activePlace = place;
                _showPlaceCard = true;
              });
              _mapController.move(LatLng(place.latitude, place.longitude), 12.0);
            },
            child: Icon(
              Icons.location_on, 
              color: markerColor, 
              size: isSelected ? 55 : 40,
            ),
          ),
        ),
      );
    }
    
    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: _currentLocation!,
          width: 20,
          height: 20,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen to the provider to automatically update if data loads slowly
    final providerPlaces = context.watch<PlaceProvider>().allPlaces;
    
    // If the provider just loaded the places and our map is empty, update the map!
    if (providerPlaces.isNotEmpty && _filteredPlaces.isEmpty && _selectedCategory == 'All') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _filteredPlaces = List.from(providerPlaces);
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        title: const Text(
          'Ghana Tourism Guide',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _activePlace != null
                  ? LatLng(_activePlace!.latitude, _activePlace!.longitude)
                  : _currentLocation ?? const LatLng(5.6037, -0.1870), // Accra fallback
              initialZoom: 6.5,
              maxZoom: 18.0, 
              onTap: (tapPosition, point) {
                if (_showPlaceCard) {
                  setState(() {
                    _showPlaceCard = false;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _currentMapUrl, 
                userAgentPackageName: 'com.ghanatourism.guide',
                maxZoom: 18.0, 
              ),
              MarkerLayer(
                markers: _buildMarkers(),
              ),
            ],
          ),

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Expanded(child: _buildFloatingSearchBar(isDark)),
                const SizedBox(width: 12),
                _buildCategoriesTopButton(isDark), 
              ],
            ),
          ),

          Positioned(
            top: 86,
            left: 16,
            child: _buildWeatherCard(isDark), 
          ),

          Positioned(
            right: 16,
            top: 86,
            child: _buildMapTools(isDark),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSlide(
              offset: _showPlaceCard ? Offset.zero : const Offset(0, 2.0),
              duration: const Duration(milliseconds: 300), 
              curve: Curves.easeInOut,
              child: _activePlace != null 
                  ? _buildBottomUI(isDark) 
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTopButton(bool isDark) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showCategoriesSheet(context, isDark),
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Icon(Icons.explore, color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20), size: 22),
            const SizedBox(width: 6),
            Text(
              'Categories', 
              style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 14)
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoriesSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 20.0),
              child: Text(
                'Filter by Category', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _categoryItem(Icons.grid_view, 'All', Colors.grey, isDark),
                  const SizedBox(width: 16),
                  _categoryItem(Icons.account_balance, 'Historical', Colors.amber, isDark),
                  const SizedBox(width: 16),
                  _categoryItem(Icons.eco, 'Nature', Colors.green, isDark),
                  const SizedBox(width: 16),
                  _categoryItem(Icons.pets, 'Wildlife', Colors.green.shade800, isDark),
                  const SizedBox(width: 16),
                  _categoryItem(Icons.beach_access, 'Beach', Colors.blue, isDark),
                  const SizedBox(width: 16),
                  _categoryItem(Icons.palette, 'Cultural', Colors.purple, isDark),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            const SizedBox(height: 10), 
          ],
        ),
      ),
    );
  }

  Widget _categoryItem(IconData icon, String label, Color iconColor, bool isDark) {
    final isSelected = _selectedCategory == label;
    
    return GestureDetector(
      onTap: () {
        _selectedCategory = label;
        _filterPlaces(); 
        Navigator.pop(context); 
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryGreen.withValues(alpha: 0.15) : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Icon(icon, color: isSelected ? AppColors.primaryGreen : (isDark ? Colors.white : iconColor), size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label, 
            style: TextStyle(
              fontSize: 12, 
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, 
              color: isSelected ? AppColors.primaryGreen : (isDark ? Colors.grey[300] : Colors.black87)
            )
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingSearchBar(bool isDark) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: TextField(
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        onChanged: (value) {
          _searchQuery = value;
          _filterPlaces(); 
        },
        decoration: InputDecoration(
          hintText: 'Search for places, regions...',
          hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[500], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildWeatherCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_queue, color: Colors.orangeAccent, size: 30),
              const SizedBox(width: 8),
              Text(_temperature, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            ],
          ),
          const SizedBox(height: 6),
          Text(_cityName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.grey[300] : Colors.black87)),
          const SizedBox(height: 2),
          Text(_weatherCondition, style: TextStyle(fontSize: 12, color: isDark ? Colors.greenAccent : AppColors.primaryGreen)),
        ],
      ),
    );
  }

  Widget _buildMapTools(bool isDark) {
    return Column(
      children: [
        InkWell(
          onTap: _isFetchingLocation ? null : _findMe, 
          child: _mapIconButton(
            Icons.my_location, 
            'My Location', 
            isDark, 
            isLoading: _isFetchingLocation
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _showMapLayersSheet(context, isDark),
          child: _mapIconButton(Icons.layers, 'Map Layers', isDark),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _resetCompass,
          child: _mapIconButton(Icons.explore, 'Compass', isDark),
        ),
      ],
    );
  }

  Widget _mapIconButton(IconData icon, String label, bool isDark, {bool isLoading = false}) {
    return Container(
      width: 75,
      height: 75,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, 
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
             SizedBox(
               height: 24, 
               width: 24, 
               child: CircularProgressIndicator(strokeWidth: 2, color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20))
             )
          else
             Icon(icon, size: 26, color: isDark ? Colors.white : Colors.black87),
          const SizedBox(height: 4),
          Text(
            label, 
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomUI(bool isDark) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildPlacePreviewCard(isDark),
      ),
    );
  }

  Widget _buildPlacePreviewCard(bool isDark) {
    return Container(
      width: double.infinity, 
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              _activePlace!.imageUrl, 
              width: double.infinity, 
              height: 120, 
              fit: BoxFit.fill, 
              errorBuilder: (context, error, stackTrace) => Container(color: isDark ? Colors.grey[800] : Colors.grey[200], width: double.infinity, height: 120),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_activePlace!.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('⭐ ${_activePlace!.rating} (${_activePlace!.reviewCount})', style: TextStyle(fontSize: 13, color: isDark ? Colors.grey[400] : Colors.grey[600])),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 18, color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20)),
            ],
          ),
        ],
      ),
    );
  }
}