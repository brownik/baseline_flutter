import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/service/network_service.dart';
import 'package:injectable/injectable.dart';

import 'network_channel_data_source.dart';

@Singleton(as: NetworkChannelDataSource)
class NetworkChannelDataSourceImpl implements NetworkChannelDataSource {
  final NetworkService _service;

  NetworkChannelDataSourceImpl(this._service);

  @override
  Stream<ResultState> registerNetwork(ChannelSendData data) =>
      _service.registerNetwork(data);

  @override
  Future<ResultState> unRegisterNetwork(ChannelSendData data) =>
      _service.unRegisterNetwork(data);
}
