import 'dart:async';

import 'package:common_model/geocoding/forward/forward_geocoding_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_util/extension/iterable_extension.dart';
import 'package:core_data/repository/geocoding/geocoding_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class ForwardGeocodingUseCase {
  final GeocodingRepository _repository;

  ForwardGeocodingUseCase(this._repository);

  Future<ResultState<List<ForwardGeocodingDetailData>>> invoke(
    String address,
  ) async => await _repository
      .forwardGeocoding(address, 1, 100)
      .then((result) {
        if (result.status == 'OK') {
          if (result.addresses.isNotNullOrEmpty) {
            return ResultState<List<ForwardGeocodingDetailData>>.Success(
              result.addresses,
            );
          } else {
            return ResultState<List<ForwardGeocodingDetailData>>.Error(
              faultAddressError,
            );
          }
        } else {
          return ResultState<List<ForwardGeocodingDetailData>>.Error(
            forwardGeocodingError,
          );
        }
      })
      .onError((e, _) {
        return ResultState<List<ForwardGeocodingDetailData>>.Error(
          forwardGeocodingError,
        );
      });
}
