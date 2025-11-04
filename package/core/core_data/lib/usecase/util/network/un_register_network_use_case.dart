import 'dart:async';

import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/network/network_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class UnRegisterNetworkUseCase {
  final NetworkRepository _repository;

  UnRegisterNetworkUseCase(this._repository);

  Future<ResultState> invoke() {
    final sendData = ChannelSendData(key: 'unRegister');
    return _repository.unRegisterNetwork(sendData);
  }
}
