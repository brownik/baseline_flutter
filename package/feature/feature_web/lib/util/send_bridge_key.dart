enum SendBridgeKey {
  onBackPress('onBackPress'), // 물리 백 버튼
  appConfig('appConfig'), // 앱 정보
  returnOnCreateWindow('returnOnCreateWindow'), // 새창 결과 전송
  sendImage('sendImage'), // 이미지
  sendLocation('sendLocation'); // 위치

  const SendBridgeKey(this.key);

  final String key;

  static SendBridgeKey getKey(String key) =>
      SendBridgeKey.values.firstWhere((e) => e.key == key);
}
