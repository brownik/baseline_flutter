import 'dart:convert';

import 'package:common_model/common/channel/receive/channel_receive_data.dart';
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/base_log.dart';
import 'package:flutter/services.dart';

extension EventChannelExtension on EventChannel {
  static const String CLASS_NAME = 'EventChannel';

  Stream<ResultState> receiveBroadcast(ChannelSendData data) =>
      receiveBroadcastStream(jsonEncode(data.toJson())).map((event) {
        BaseLog.debugLog('$CLASS_NAME.event: $event');
        if (event != null) {
          final result = ChannelReceiveData.fromJson(jsonDecode(event));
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
      });
}
