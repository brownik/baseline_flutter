import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/common/preferences/preferences_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetPreferencesUseCase {
  final CommonRepository _repository;

  GetPreferencesUseCase(
    this._repository,
  );

  Future<ResultState> invoke(String key, dynamic defaultValue) async {
    final sendData = ChannelSendData(
      key: 'getPreferences',
      data: PreferencesData(key: key, defaultValue: defaultValue).toJson(),
    );
    return await _repository.getPreferences(sendData);
  }
}
