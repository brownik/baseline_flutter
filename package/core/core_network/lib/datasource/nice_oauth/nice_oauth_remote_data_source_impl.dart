import 'package:core_network/service/nice_oauth/nice_oauth_service.dart';
import 'package:injectable/injectable.dart';

import 'nice_oauth_remote_data_source.dart';

@LazySingleton(as: NiceOauthRemoteDataSource)
class NiceOauthRemoteDataSourceImpl implements NiceOauthRemoteDataSource {
  final NiceOauthService _service;

  NiceOauthRemoteDataSourceImpl(this._service);

  @override
  Future<String> revokeNiceOauthToken(String accessToken, String clientId) {
    // TODO: implement revokeNiceOauthToken
    throw UnimplementedError();
  }

  @override
  Future<String> getNiceOauthToken(String clientId, String clientSecret) {
    // TODO: implement getNiceOauthToken
    throw UnimplementedError();
  }

  @override
  Future<String> getNiceOauthCryptoToken(
    String accessToken,
    String clientId,
    String requestDateTime,
    String requestNumber,
    String currentId,
    String encryptionMode,
  ) {
    // TODO: implement getNiceOauthToken
    throw UnimplementedError();
  }
}
