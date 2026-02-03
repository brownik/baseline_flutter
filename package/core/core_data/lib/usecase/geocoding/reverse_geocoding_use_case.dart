import 'dart:async';

import 'package:common_model/geocoding/reverse/reverse_geocoding_data.dart';
import 'package:common_model/util/location/location_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/base_log.dart';
import 'package:core_data/repository/geocoding/geocoding_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class ReverseGeocodingUseCase {
  final GeocodingRepository _repository;

  ReverseGeocodingUseCase(
    this._repository,
  );

  Future<ResultState<List<ReverseGeocodingDetailData>>> invoke(
    LocationData data,
  ) async =>
      await _repository
          .reverseGeocoding(
        '${data.lng},${data.lat}',
        'addr',
        // 'roadaddr',
        // 'legalcode',
        'json',
      )
          .then((result) {
        if (result.status.name == 'ok') {
          return ResultState<List<ReverseGeocodingDetailData>>.Success(
            result.results,
          );
        } else {
          return ResultState<List<ReverseGeocodingDetailData>>.Error();
        }
      }).onError((e, _) {
        BaseLog.debugLog(e);
        return ResultState<List<ReverseGeocodingDetailData>>.Error(e);
      });
}
