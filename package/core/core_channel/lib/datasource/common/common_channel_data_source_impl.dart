import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/service/common_service.dart';
import 'package:injectable/injectable.dart';

import 'common_channel_data_source.dart';

@Singleton(as: CommonChannelDataSource)
class CommonChannelDataSourceImpl implements CommonChannelDataSource {
  final CommonService _commonService;

  CommonChannelDataSourceImpl(
    this._commonService,
  );

  @override
  Future<ResultState> getPackageInfo(ChannelSendData data) =>
      _commonService.getPackageInfo(data);

  @override
  Future<ResultState> requestPermission(ChannelSendData data) =>
      _commonService.requestPermission(data);

  @override
  Future<ResultState> openSettings(ChannelSendData data) =>
      _commonService.openSettings(data);

  @override
  Future<ResultState> openExternalLink(ChannelSendData data) =>
      _commonService.openExternalLink(data);

  @override
  Future<ResultState> putPreferences(ChannelSendData data) =>
      _commonService.putPreferences(data);

  @override
  Future<ResultState> getPreferences(ChannelSendData data) =>
      _commonService.getPreferences(data);

  @override
  Future<ResultState> restoreCredential(ChannelSendData data) =>
      _commonService.restoreCredential(data);
}
