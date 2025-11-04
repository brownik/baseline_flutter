import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/firebase/firebase_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetTokenUseCase {
  final FirebaseRepository _repository;

  GetTokenUseCase(
    this._repository,
  );

  Future<ResultState> invoke() async {
    final sendData = ChannelSendData(
      key: 'getToken',
    );
    return await _repository.getToken(sendData);
  }
}
