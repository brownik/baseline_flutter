import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class OpenSettingsUseCase {
  final CommonRepository _repository;

  OpenSettingsUseCase(
    this._repository,
  );

  Future<ResultState> invoke() async {
    final sendData = ChannelSendData(
      key: 'openSettings',
    );
    return await _repository.openSettings(sendData);
  }
}
