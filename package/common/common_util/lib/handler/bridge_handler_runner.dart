// bridge handler 공통 실행 래퍼. timeout + try/catch + 표준 응답 envelope 보장.
// 신규 handler 작성 시 이 함수를 통해 호출하면 응답 누락/무한 대기/uncaught exception을 한 곳에서 방어.
import 'dart:async';

import 'package:common_model/common/bridge/bridge_response.dart';
import 'package:common_util/base_log.dart';

const Duration defaultBridgeTimeout = Duration(minutes: 2);

Future<Map<String, dynamic>> runBridgeHandler(
  String name,
  Future<BridgeResponse> Function() handler, {
  Duration timeout = defaultBridgeTimeout,
}) async {
  try {
    final result = await handler().timeout(
      timeout,
      onTimeout: () => BridgeResponse.error('bridge_timeout'),
    );
    return result.toJson();
  } catch (e, st) {
    BaseLog.debugLog('bridge[$name] uncaught: $e\n$st');
    return BridgeResponse.error('handler_exception', e.toString()).toJson();
  }
}
