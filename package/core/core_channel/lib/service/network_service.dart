import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:common_util/extension/event_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class NetworkService {
  static const String CHANNEL = 'NETWORK_CHANNEL';

  BasicMessageChannel get _basicMessageChannel => BasicMessageChannel(
    CHANNEL,
    StringCodec(),
  );

  EventChannel get _eventChannel => EventChannel(
    CHANNEL,
  );

  Stream<ResultState> registerNetwork(ChannelSendData data) =>
      _eventChannel.receiveBroadcast(data);

  Future<ResultState> unRegisterNetwork(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}