enum SendBridgeKey {
  onBackPress('onBackPress'), // 물리 백 버튼
  returnOnCreateWindow('returnOnCreateWindow'); // 새창 결과 전송

  const SendBridgeKey(this.key);

  final String key;

  static SendBridgeKey getKey(String key) =>
      SendBridgeKey.values.firstWhere((e) => e.key == key);
}
