import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'external_service.g.dart';

@RestApi()
abstract class ExternalService {
  factory ExternalService(final Dio dio) = _ExternalService;

  @GET('{path}')
  Future<String> getStoreVersion(@Path() String path);
}
