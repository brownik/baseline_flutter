import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/datasource/network/network_channel_data_source.dart';
import 'package:injectable/injectable.dart';

import 'network_repository.dart';

@LazySingleton(as: NetworkRepository)
class NetworkRepositoryImpl implements NetworkRepository {
  final NetworkChannelDataSource _datasource;

  NetworkRepositoryImpl(
    this._datasource,
  );

  @override
  Stream<ResultState> registerNetwork(ChannelSendData data) =>
      _datasource.registerNetwork(data);

  @override
  Future<ResultState> unRegisterNetwork(ChannelSendData data) =>
      _datasource.unRegisterNetwork(data);
}
