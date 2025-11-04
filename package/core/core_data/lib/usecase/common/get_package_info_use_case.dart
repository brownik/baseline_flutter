import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../repository/common/common_repository.dart';

@injectable
class GetPackageInfoUseCase {
  final CommonRepository _repository;

  GetPackageInfoUseCase(this._repository);

  Future<ResultState> invoke<T>() async {
    final sendData = ChannelSendData(
      key: 'getPackageInfo',
    );

    return await _repository.getPackageInfo(sendData);
  }
}
