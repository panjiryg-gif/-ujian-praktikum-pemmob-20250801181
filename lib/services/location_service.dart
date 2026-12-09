import 'package:geolocator/geolocator.dart';

class LocationService {
  static const double fallbackLat = -6.1754;
  static const double fallbackLng = 106.8272;

  Future<({double latitude, double longitude})> getCurrentCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (latitude: fallbackLat, longitude: fallbackLng);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (latitude: fallbackLat, longitude: fallbackLng);
      }

      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      return (latitude: position.latitude, longitude: position.longitude);
    } catch (_) {
      return (latitude: fallbackLat, longitude: fallbackLng);
    }
  }
}

