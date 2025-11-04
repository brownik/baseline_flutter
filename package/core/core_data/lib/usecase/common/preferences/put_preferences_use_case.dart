import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/common/preferences/preferences_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class PutPreferencesUseCase {
  final CommonRepository _repository;

  PutPreferencesUseCase(
    this._repository,
  );

  Future<ResultState> invoke<T>(
    String key,
    T value,
  ) async {
    final sendData = ChannelSendData(
      key: 'putPreferences',
      data: PreferencesData(key: key, value: value)
          .toJson(),
    );
    return await _repository.putPreferences(sendData);
  }
}
