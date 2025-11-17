import 'package:geolocator/geolocator.dart';
import 'permission_service.dart';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    if (!await PermissionService.requestLocationPermission()) return null;
    
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  static double calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}