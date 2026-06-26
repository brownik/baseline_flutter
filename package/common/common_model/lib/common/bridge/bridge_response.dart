// web ↔ native bridge 표준 응답 envelope. 신규 handler는 이 형식으로 통일.
// 기존 handler는 웹과의 계약 호환을 위해 그대로 둠.
class BridgeResponse {
  final bool ok;
  final dynamic data;
  final String? error;
  final String? reason;

  const BridgeResponse._({
    required this.ok,
    this.data,
    this.error,
    this.reason,
  });

  factory BridgeResponse.ok([dynamic data]) =>
      BridgeResponse._(ok: true, data: data);

  factory BridgeResponse.cancelled(String reason) =>
      BridgeResponse._(ok: false, error: 'cancelled', reason: reason);

  factory BridgeResponse.error(String code, [String? reason]) =>
      BridgeResponse._(ok: false, error: code, reason: reason);

  Map<String, dynamic> toJson() => {
        'ok': ok,
        if (data != null) 'data': data,
        if (error != null) 'error': error,
        if (reason != null) 'reason': reason,
      };
}
