import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/common/user/user_info_data.dart';
import 'package:common_resource/strings/messages.dart';

abstract class SignBlocState extends BaseBlocState {}

class SignInitialState extends SignBlocState {}

class SignInRequestState extends SignBlocState {}

class SignInSuccessState extends SignBlocState {
  final SignInData signInData;

  SignInSuccessState({
    required this.signInData,
  });

  @override
  List<Object?> get props => [
        signInData,
      ];
}

class SignInCompleteState extends SignBlocState {
  final UserInfoData userInfoData;

  SignInCompleteState({
    required this.userInfoData,
  });

  @override
  List<Object?> get props => [
        userInfoData,
      ];
}

class SignInErrorState extends SignBlocState {
  final String error;

  SignInErrorState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class SignOutSuccessState extends SignBlocState {}

class SignOutSignOutState extends SignBlocState {
  final String error;

  SignOutSignOutState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
