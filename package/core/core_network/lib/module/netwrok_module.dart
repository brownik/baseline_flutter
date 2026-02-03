import 'package:common_resource/strings/keys.dart';
import 'package:core_network/service/common/common_service.dart';
import 'package:core_network/service/nice_oauth/nice_oauth_service.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../service/external/external_service.dart';
import '../service/geocoding/geocoding_service.dart';
import '../util/logging_interceptor.dart';

@module
abstract class NetworkModule {
  @singleton
  Dio get _externalDio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(LoggingInterceptor());

  @singleton
  Dio get _niceOauthDio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(LoggingInterceptor());

  @singleton
  Dio get _commonDio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(LoggingInterceptor());

  @singleton
  Dio get _geocodingDio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-NCP-APIGW-API-KEY-ID': naverMapClientId,
        'X-NCP-APIGW-API-KEY': naverMapClientSecret,
      },
    ),
  )..interceptors.add(LoggingInterceptor());

  @singleton
  Dio get _mapDio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Accept': 'application/json'},
    ),
  )..interceptors.add(LoggingInterceptor());

  @singleton
  ExternalService provideExternalService() => ExternalService(_externalDio);

  @singleton
  NiceOauthService provideNiceOauthService() => NiceOauthService(_niceOauthDio);

  @singleton
  CommonService provideCommonService() => CommonService(_commonDio);

  @singleton
  GeocodingService provideGeocodingService() => GeocodingService(_geocodingDio);
}
