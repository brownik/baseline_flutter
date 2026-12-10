// Native COMMON_CHANNEL 호출 service. channel 인스턴스는 1회 생성하여 재사용.
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/basic_message_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class CommonService {
  static const String CHANNEL = 'COMMON_CHANNEL';

  final BasicMessageChannel<String> _basicMessageChannel =
      const BasicMessageChannel(CHANNEL, StringCodec());

  Future<ResultState> getPackageInfo(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  // 권한 다이얼로그는 사용자 응답 대기 시간이 길어 더 큰 timeout 적용.
  Future<ResultState> requestPermission(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(
        data,
        timeout: const Duration(minutes: 2),
      );

  Future<ResultState> openSettings(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> openExternalLink(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> putPreferences(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  Future<ResultState> getPreferences(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(data);

  // Restore Credentials: 키 생성/조회는 Google Play 서비스 응답을 기다리므로 timeout을 넉넉히 둔다.
  Future<ResultState> restoreCredential(ChannelSendData data) =>
      _basicMessageChannel.sendAndReceive(
        data,
        timeout: const Duration(seconds: 30),
      );
}
