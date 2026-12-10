import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/service/firebase_service.dart';
import 'package:injectable/injectable.dart';

import 'firebase_channel_data_source.dart';

@Singleton(as: FirebaseChannelDataSource)
class FirebaseChannelDataSourceImpl implements FirebaseChannelDataSource {
  final FirebaseService _service;

  FirebaseChannelDataSourceImpl(this._service);

  @override
  Future<ResultState> getToken(ChannelSendData data) => _service.getToken(data);

  @override
  Future<ResultState> getRemoteConfig(ChannelSendData data) =>
      _service.getRemoteConfig(data);

  @override
  Future<ResultState> getNotificationTap(ChannelSendData data) =>
      _service.getNotificationTap(data);

  @override
  Stream<void> get notificationTapSignals => _service.notificationTapSignals;
}
