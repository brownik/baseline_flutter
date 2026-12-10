// Native SOCIAL_CHANNEL 호출 service. channel 인스턴스는 1회 생성하여 재사용.
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class SocialService {
  static const String CHANNEL = 'SOCIAL_CHANNEL';

  final BasicMessageChannel<String> _basicMessageChannel =
      const BasicMessageChannel(CHANNEL, StringCodec());

  // signIn은 외부 OAuth 화면 응답까지 대기. 사용자 인터랙션 시간 고려.
  Future<ResultState> signIn(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(
        data,
        timeout: const Duration(minutes: 3),
      );

  Future<ResultState> signOut(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> signDelete(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> share(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(
        data,
        timeout: const Duration(minutes: 2),
      );

  Future<ResultState> openMap(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> openNavi(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);
}
