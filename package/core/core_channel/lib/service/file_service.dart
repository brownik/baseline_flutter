// Native FILE_CHANNEL 호출 service. channel 인스턴스는 1회 생성하여 재사용.
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/event_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class FileService {
  static const String CHANNEL = 'FILE_CHANNEL';

  final EventChannel _eventChannel = const EventChannel(CHANNEL);

  Stream<ResultState> fileDownload(ChannelSendData data) =>
      _eventChannel.receiveBroadcast(data);
}
