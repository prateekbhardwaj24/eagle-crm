import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class LocationService {
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied');
    } 

    return await Geolocator.getCurrentPosition();
  }

  double calculateDistance(double startLat, double startLng, double endLat, double endLat2) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLat2);
  }

  bool isWithinGeofence(Position current, double centerLat, double centerLng, double radiusInMeters) {
    final distance = calculateDistance(current.latitude, current.longitude, centerLat, centerLng);
    return distance <= radiusInMeters;
  }
}
