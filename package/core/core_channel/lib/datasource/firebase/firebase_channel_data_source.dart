import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';

abstract class FirebaseChannelDataSource {
  Future<ResultState> getToken(ChannelSendData data);

  Future<ResultState> getRemoteConfig(ChannelSendData data);

  Future<ResultState> getNotificationTap(ChannelSendData data);

  Stream<void> get notificationTapSignals;
}
