import 'dart:async';

import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/network/network_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class RegisterNetworkUseCase {
  final NetworkRepository _repository;

  RegisterNetworkUseCase(this._repository);

  Stream<ResultState> invoke() {
    final sendData = ChannelSendData(key: 'register');
    return _repository.registerNetwork(sendData);
  }
}
