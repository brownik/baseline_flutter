import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class SocialService {
  static const String CHANNEL = 'SOCIAL_CHANNEL';

  BasicMessageChannel get _basicMessageChannel => BasicMessageChannel(
        CHANNEL,
        StringCodec(),
      );

  Future<ResultState> signIn(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> signOut(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> signDelete(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> share(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> openMap(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}
