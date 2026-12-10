import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';

abstract class CommonChannelDataSource {
  Future<ResultState> getPackageInfo(ChannelSendData data);

  Future<ResultState> requestPermission(ChannelSendData data);

  Future<ResultState> openSettings(ChannelSendData data);

  Future<ResultState> openExternalLink(ChannelSendData data);

  Future<ResultState> putPreferences(ChannelSendData data);

  Future<ResultState> getPreferences(ChannelSendData data);

  Future<ResultState> restoreCredential(ChannelSendData data);
}
