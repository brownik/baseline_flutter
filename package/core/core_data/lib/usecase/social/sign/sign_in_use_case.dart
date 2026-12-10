import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class SignInUseCase {
  final SocialRepository _repository;

  SignInUseCase(this._repository);

  Future<ResultState<SignInData>> invoke(SocialType type) async {
    final sendData = ChannelSendData(key: 'signIn', data: {'type': type.code});
    return _repository.signIn(sendData).then((result) {
      if (result is Success) {
        final resultData = SignInData.fromJson(result.data);
        return ResultState<SignInData>.Success(resultData);
      } else if (result is Error) {
        return ResultState<SignInData>.Error(result.error);
      } else {
        return ResultState<SignInData>.Error(commonError);
      }
    });
  }
}
