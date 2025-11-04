import 'package:geolocator/geolocator.dart';

class GeoLocatorUtil {
  static Future<bool> get isLocationServiceEnabled =>
      Geolocator.isLocationServiceEnabled();

  static Future<Position> get getCurrentPosition =>
      Geolocator.getCurrentPosition();
}
