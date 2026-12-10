import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/datasource/common/common_channel_data_source.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:core_network/datasource/common/common_remote_data_source.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CommonRepository)
class CommonRepositoryImpl implements CommonRepository {
  final CommonRemoteDataSource _remoteDataSource;
  final CommonChannelDataSource _channelDataSource;

  CommonRepositoryImpl(this._remoteDataSource, this._channelDataSource);

  @override
  Future<ResultState> getPreferences(ChannelSendData data) =>
      _channelDataSource.getPreferences(data);

  @override
  Future<ResultState> restoreCredential(ChannelSendData data) =>
      _channelDataSource.restoreCredential(data);

  @override
  Future<ResultState> requestPermission(ChannelSendData data) =>
      _channelDataSource.requestPermission(data);

  @override
  Future<ResultState> openSettings(ChannelSendData data) =>
      _channelDataSource.openSettings(data);

  @override
  Future<ResultState> openExternalLink(ChannelSendData data) =>
      _channelDataSource.openExternalLink(data);

  @override
  Future<ResultState> getPackageInfo(ChannelSendData data) =>
      _channelDataSource.getPackageInfo(data);

  @override
  Future<ResultState> putPreferences(ChannelSendData data) =>
      _channelDataSource.putPreferences(data);
}
