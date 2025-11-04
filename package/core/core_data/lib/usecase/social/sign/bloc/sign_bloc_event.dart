import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_model/common/user/user_info_data.dart';
import 'package:common_model/social/social_type.dart';

abstract class SignBlocEvent extends BaseBlocEvent {
  @override
  List<Object?> get props => [];
}

class TrySignInEvent extends SignBlocEvent {
  final SocialType socialType;

  TrySignInEvent({
    required this.socialType,
  });

  @override
  List<Object?> get props => [
        socialType,
      ];
}

class SignInCompleteEvent extends SignBlocEvent {
  final UserInfoData userInfoData;

  SignInCompleteEvent({
    required this.userInfoData,
  });

  @override
  List<Object?> get props => [
        userInfoData,
      ];
}

class TrySignOutEvent extends SignBlocEvent {
  final SocialType socialType;

  TrySignOutEvent({
    required this.socialType,
  });

  @override
  List<Object?> get props => [
        socialType,
      ];
}
