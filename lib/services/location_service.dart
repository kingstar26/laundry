import 'package:geolocator/geolocator.dart';

class LocationService {
  // Laundry location coordinates (Chuka Town, near Chuka University)
  static const double laundryLatitude = -0.3333; // Update with actual coordinates
  static const double laundryLongitude = 37.6500; // Update with actual coordinates

  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are disabled
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<double> calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) async {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // Distance in kilometers
  }

  Future<double> calculateDeliveryFee(double customerLat, double customerLon) async {
    final distance = await calculateDistance(
      laundryLatitude,
      laundryLongitude,
      customerLat,
      customerLon,
    );

    // Base delivery fee: KES 200
    // Additional fee: KES 50 per kilometer beyond 5km
    if (distance <= 5) {
      return 200.0;
    } else {
      final extraDistance = distance - 5;
      return 200.0 + (extraDistance * 50);
    }
  }

  Map<String, double> getLaundryLocation() {
    return {
      'latitude': laundryLatitude,
      'longitude': laundryLongitude,
    };
  }
}


