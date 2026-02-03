import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class ShareUseCase {
  final SocialRepository _repository;

  ShareUseCase(this._repository);

  Future<ResultState> invoke(Map<String, dynamic> data) async {
    final sendData = ChannelSendData(key: 'shareSns', data: data);
    return _repository.share(sendData);
  }
}
