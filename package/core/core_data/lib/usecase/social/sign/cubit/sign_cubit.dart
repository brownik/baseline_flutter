import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/usecase/social/sign/cubit/sign_cubit_state.dart';
import 'package:injectable/injectable.dart';

import '../sign_in_use_case.dart';
import '../sign_out_use_case.dart';

@injectable
class SignCubit extends BaseCubit<SignCubitState> {
  final SignInUseCase _signInUseCase;
  final SignOutUseCase _signOutUseCase;

  SignCubit(this._signInUseCase, this._signOutUseCase)
    : super(SignInitialState());

  Future<SignInData?> trySignIn(SocialType socialType) async {
    emit(SignRequestState());
    final result = await _signInUseCase.invoke(socialType);
    switch (result) {
      case Success<SignInData>():
        return result.data;
      case Error<SignInData>():
        emit(SignErrorState(error: result.error));
        break;
      default:
        emit(SignErrorState());
        break;
    }
    return null;
  }

  void signInSuccess() {
    emit(SignInSuccessState());
  }

  Future<void> trySignOut(SocialType socialType) async {
    emit(SignRequestState());
    final result = await _signOutUseCase.invoke(socialType).then((result) {
      if (result is Success) {
        return SignOutSuccessState();
      } else if (result is Error) {
        return SignErrorState(error: result.error);
      } else {
        return SignErrorState();
      }
    });
    emit(result);
  }
}
