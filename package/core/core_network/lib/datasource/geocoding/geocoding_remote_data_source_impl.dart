import 'package:core_network/service/geocoding/geocoding_service.dart';
import 'package:injectable/injectable.dart';
import 'package:common_model/geocoding/forward/forward_geocoding_data.dart';
import 'package:common_model/geocoding/reverse/reverse_geocoding_data.dart';

import 'geocoding_remote_data_source.dart';

@LazySingleton(as: GeocodingRemoteDataSource)
class GeocodingRemoteDataSourceImpl implements GeocodingRemoteDataSource {
  final GeocodingService _service;

  GeocodingRemoteDataSourceImpl(this._service);

  @override
  Future<ForwardGeocodingData> forwardGeocoding(
    String query,
    int page,
    int count,
  ) =>
      _service.forwardGeocoding(
        query,
        page,
        count,
      );

  @override
  Future<ReverseGeocodingData> reverseGeocoding(
    String coords,
    String orders,
    String output,
  ) =>
      _service.reverseGeocoding(
        coords,
        orders,
        output,
      );
}
