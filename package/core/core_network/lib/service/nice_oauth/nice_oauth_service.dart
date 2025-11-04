import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'nice_oauth_service.g.dart';

@RestApi(baseUrl: 'https://svc.niceapi.co.kr:22001/digital/niceid/')
abstract class NiceOauthService {
  factory NiceOauthService(final Dio dio) = _NiceOauthService;

  @GET('oauth/oauth/token')
  Future<String> getNiceOauthToken(
    @Header('Authorization') String authorization,
  );

  @GET('oauth/oauth/token/revokeById')
  Future<String> revokeNiceOauthToken(
    @Header('Authorization') String authorization,
  );

  @GET('oauth/oauth/token')
  Future<String> getNiceOauthCryptoToken(
    @Header('Authorization') String authorization,
    String requestDateTime,
    String requestNumber,
    String currentId,
    String encryptionMode,
  );
}
