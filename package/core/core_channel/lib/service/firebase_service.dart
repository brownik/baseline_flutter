// Native FIREBASE_CHANNEL 호출 service. channel 인스턴스는 1회 생성하여 재사용.
import 'dart:async';

import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class FirebaseService {
  static const String CHANNEL = 'FIREBASE_CHANNEL';

  final BasicMessageChannel<String> _basicMessageChannel =
      const BasicMessageChannel(CHANNEL, StringCodec());

  Future<ResultState> getToken(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> getRemoteConfig(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}
