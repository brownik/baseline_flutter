import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/event_channel_extension.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@singleton
class FileService {
  static const String CHANNEL = 'FILE_CHANNEL';

  EventChannel get _eventChannel => EventChannel(
        CHANNEL,
      );

  Stream<ResultState> fileDownload(ChannelSendData data) =>
      _eventChannel.receiveBroadcast(data);
}
