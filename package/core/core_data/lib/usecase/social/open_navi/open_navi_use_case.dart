// 길안내 앱 열기 use case. native openNavi는 {lat, lng, title, socialType}(문자열)를 받는다 (socialType K: 카카오내비)
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class OpenNaviUseCase {
  final SocialRepository _repository;

  OpenNaviUseCase(this._repository);

  Future<ResultState> invoke(Map<String, dynamic> data) async {
    final sendData = ChannelSendData(key: 'openNavi', data: data);
    return _repository.openNavi(sendData);
  }
}
