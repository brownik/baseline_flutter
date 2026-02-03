import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'package:common_model/geocoding/forward/forward_geocoding_data.dart';
import 'package:common_model/geocoding/reverse/reverse_geocoding_data.dart';

part 'geocoding_service.g.dart';

@RestApi(baseUrl: 'https://maps.apigw.ntruss.com')
abstract class GeocodingService {
  factory GeocodingService(final Dio dio) = _GeocodingService;

  @GET('/map-geocode/v2/geocode')
  Future<ForwardGeocodingData> forwardGeocoding(
    @Query('query') String query,
    @Query('page') int page,
    @Query('count') int count,
  );

  @GET('/map-reversegeocode/v2/gc')
  Future<ReverseGeocodingData> reverseGeocoding(
    @Query('coords') String coords,
    @Query('orders') String orders,
    @Query('output') String output,
  );
}
