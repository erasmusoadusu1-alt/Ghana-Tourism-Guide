import 'dart:math' as math;
import 'package:location/location.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  final Location _location = Location();

  // Check if location services are enabled
  Future<bool> checkLocationPermission() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return false;
      }
    }

    return true;
  }

  // Get current location
  Future<LatLng?> getCurrentLocation() async {
    try {
      final locationData = await _location.getLocation();
      return LatLng(locationData.latitude!, locationData.longitude!);
    } catch (e) {
      return null;
    }
  }

  // Stream of location changes
  Stream<LocationData> getLocationStream() {
    return _location.onLocationChanged;
  }

  // Calculate distance between two points (in kilometers)
  double calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    double lat1Rad = point1.latitude * (3.141592653589793 / 180);
    double lat2Rad = point2.latitude * (3.141592653589793 / 180);
    double deltaLatRad =
        (point2.latitude - point1.latitude) * (3.141592653589793 / 180);
    double deltaLngRad =
        (point2.longitude - point1.longitude) * (3.141592653589793 / 180);

    double a =
        math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  // Get directions URL for Google Maps
  String getDirectionsUrl(LatLng origin, LatLng destination) {
    return 'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&travelmode=driving';
  }
}
