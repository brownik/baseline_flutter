import 'package:common_model/geocoding/forward/forward_geocoding_data.dart';
import 'package:common_model/geocoding/reverse/reverse_geocoding_data.dart';

abstract class GeocodingRemoteDataSource {
  Future<ForwardGeocodingData> forwardGeocoding(
    String query,
    int page,
    int count,
  );

  Future<ReverseGeocodingData> reverseGeocoding(
    String coords,
    String orders,
    String output,
  );
}
