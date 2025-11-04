import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class SignOutUseCase {
  final SocialRepository _repository;

  SignOutUseCase(
    this._repository,
  );

  Future<ResultState> invoke(SocialType type) async {
    final sendData = ChannelSendData(
      key: 'signOut',
      data: {
        'type': type.name,
      },
    );
    return _repository.signOut(sendData);
  }
}
