abstract class NiceOauthRemoteDataSource {
  Future<String> getNiceOauthToken(String clientId, String clientSecret);

  Future<String> revokeNiceOauthToken(String accessToken, String clientId);

  Future<String> getNiceOauthCryptoToken(
    String accessToken,
    String clientId,
    String requestDateTime,
    String requestNumber,
    String currentId,
    String encryptionMode,
  );
}
