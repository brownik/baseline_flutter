import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class CommonService {
  static const String CHANNEL = 'COMMON_CHANNEL';

  BasicMessageChannel get _basicMessageChannel => BasicMessageChannel(
    CHANNEL,
    StringCodec(),
  );

  Future<ResultState> getPackageInfo(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> requestPermission(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> openSettings(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> openExternalLink(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> putPreferences(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> getPreferences(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}
