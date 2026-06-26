// BasicMessageChannel 호출 helper. timeout 가드를 default로 적용해 native reply 누락 시
// 호출 측 Future가 영원히 pending되는 것을 방지.
import 'dart:async';
import 'dart:convert';

import 'package:common_model/common/channel/receive/channel_receive_data.dart';
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/base_log.dart';
import 'package:flutter/services.dart';

// 채널 호출 default timeout. 권한/소셜 로그인 등 사용자 인터랙션이 긴 경우는 caller가 더 큰 값 명시.
const Duration defaultChannelTimeout = Duration(seconds: 15);

extension BaseMessageChannelExtension on BasicMessageChannel {
  static const String CLASS_NAME = 'BasicMessageChannel';

  Future<ResultState> sendAndReceive(
    ChannelSendData data, {
    Duration timeout = defaultChannelTimeout,
  }) {
    BaseLog.debugLog('$CLASS_NAME.sendAndReceive: ${data.key}');
    return send(jsonEncode(data.toJson()))
        .timeout(
          timeout,
          onTimeout: () => null,
        )
        .then((response) {
      BaseLog.debugLog('$CLASS_NAME.response: $response');
      if (response != null) {
        final result = ChannelReceiveData.fromJson(jsonDecode(response));
        if (result.success) {
          BaseLog.debugLog('$CLASS_NAME.success: ${result.data}');
          return ResultState.Success(result.data);
        } else {
          BaseLog.debugLog('$CLASS_NAME.error: ${result.error}');
          return ResultState.Error(result.error ?? '');
        }
      } else {
        BaseLog.debugLog('$CLASS_NAME.timeout: ${data.key}');
        return ResultState.Error('channel_timeout');
      }
    }).onError((e, _) {
      BaseLog.debugLog('$CLASS_NAME.onError: $e');
      return ResultState.Error(e.toString());
    });
  }
}
