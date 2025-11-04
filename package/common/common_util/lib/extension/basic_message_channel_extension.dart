import 'dart:convert';

import 'package:common_model/common/channel/receive/channel_receive_data.dart';
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/base_log.dart';
import 'package:flutter/services.dart';

extension BaseMessageChannelExtension on BasicMessageChannel {
  static const String CLASS_NAME = 'BasicMessageChannel';

  Future<ResultState> sendAndReceive(ChannelSendData data) {
    BaseLog.debugLog('$CLASS_NAME.sendAndReceive: ${data.key}');
    return send(jsonEncode(data.toJson())).then((response) {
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
        BaseLog.debugLog('$CLASS_NAME.error');
        return ResultState.Error();
      }
    }).onError((e, _) {
      BaseLog.debugLog('$CLASS_NAME.onError: $e');
      return ResultState.Error(e.toString());
    });
  }
}
