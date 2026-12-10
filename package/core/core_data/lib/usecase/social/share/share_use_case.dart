import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class ShareUseCase {
  final SocialRepository _repository;

  ShareUseCase(this._repository);

  // 네이티브(Android/iOS SnsShareData)는 {socialType, data} 형태로 디코드한다.
  Future<ResultState> invoke(String socialType, Map<String, dynamic> data) async {
    final sendData = ChannelSendData(
      key: 'shareSns',
      data: {'socialType': socialType, 'data': data},
    );
    return _repository.share(sendData);
  }
}
