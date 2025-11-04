import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/firebase/remote_config/remote_config_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/firebase/firebase_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetRemoteConfigUseCase {
  final FirebaseRepository _repository;

  GetRemoteConfigUseCase(
    this._repository,
  );

  Future<ResultState> invoke<T>(String key) async {
    final sendData = ChannelSendData(
      key: 'getRemoteConfig',
      data: RemoteConfigData(key: key).toJson(),
    );
    return await _repository.getToken(sendData);
  }
}
