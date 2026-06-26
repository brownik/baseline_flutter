// Native NETWORK_CHANNEL 호출 service.
// EventChannel(register stream)과 BasicMessageChannel(unRegister 단발성)을 분리된 channel name으로 사용.
// 같은 name으로 두 채널을 등록하면 iOS binary messenger에서 codec mismatch로 NSRangeException 크래시 발생.
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:common_util/extension/event_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class NetworkService {
  static const String CHANNEL = 'NETWORK_CHANNEL';
  static const String STREAM_CHANNEL = 'NETWORK_CHANNEL_STREAM';

  final BasicMessageChannel<String> _basicMessageChannel =
      const BasicMessageChannel(CHANNEL, StringCodec());

  final EventChannel _eventChannel = const EventChannel(STREAM_CHANNEL);

  Stream<ResultState> registerNetwork(ChannelSendData data) =>
      _eventChannel.receiveBroadcast(data);

  Future<ResultState> unRegisterNetwork(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}
