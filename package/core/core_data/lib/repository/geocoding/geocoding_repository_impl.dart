import 'package:common_model/geocoding/forward/forward_geocoding_data.dart';
import 'package:common_model/geocoding/reverse/reverse_geocoding_data.dart';
import 'package:core_network/datasource/geocoding/geocoding_remote_data_source.dart';
import 'package:injectable/injectable.dart';

import 'geocoding_repository.dart';

@LazySingleton(as: GeocodingRepository)
class GeocodingRepositoryImpl implements GeocodingRepository {
  final GeocodingRemoteDataSource _remoteDataSource;

  GeocodingRepositoryImpl(
    this._remoteDataSource,
  );

  @override
  Future<ForwardGeocodingData> forwardGeocoding(
    String query,
    int page,
    int count,
  ) =>
      _remoteDataSource.forwardGeocoding(query, page, count);

  @override
  Future<ReverseGeocodingData> reverseGeocoding(
    String coords,
    String orders,
    String output,
  ) =>
      _remoteDataSource.reverseGeocoding(
        coords,
        orders,
        output,
      );
}
