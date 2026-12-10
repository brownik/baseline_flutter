import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/datasource/firebase/firebase_channel_data_source.dart';
import 'package:injectable/injectable.dart';

import 'firebase_repository.dart';

@LazySingleton(as: FirebaseRepository)
class FirebaseRepositoryImpl implements FirebaseRepository {
  final FirebaseChannelDataSource _datasource;

  FirebaseRepositoryImpl(
    this._datasource,
  );

  @override
  Future<ResultState> getToken(ChannelSendData data) =>
      _datasource.getToken(data);

  @override
  Future<ResultState> getRemoteConfig(ChannelSendData data) =>
      _datasource.getRemoteConfig(data);

  @override
  Future<ResultState> getNotificationTap(ChannelSendData data) =>
      _datasource.getNotificationTap(data);

  @override
  Stream<void> get notificationTapSignals => _datasource.notificationTapSignals;
}
