import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/usecase/social/sign/bloc/sign_bloc_event.dart';
import 'package:core_data/usecase/social/sign/bloc/sign_bloc_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../sign_in_use_case.dart';
import '../sign_out_use_case.dart';

@injectable
class SignBloc extends BaseBloc<SignBlocEvent, SignBlocState> {
  final SignInUseCase _signInUseCase;
  final SignOutUseCase _signOutUseCase;

  SignBloc(
    this._signInUseCase,
    this._signOutUseCase,
  ) : super(SignInitialState()) {
    on<TrySignInEvent>(_trySignInEvent);
    on<SignInCompleteEvent>(_signInCompleteEvent);
    on<TrySignOutEvent>(_signOutEvent);
  }

  Future<void> _trySignInEvent(
    TrySignInEvent event,
    Emitter<SignBlocState> emit,
  ) async {
    emit(SignInRequestState());
    final result = await _signInUseCase.invoke(event.socialType).then(
      (result) {
        switch (result) {
          case Success():
            if (result.data == null) {
              return SignInErrorState();
            } else {
              final data = SignInData.fromJson(result.data!);
              return SignInSuccessState(signInData: data);
            }
          case Error():
            return SignInErrorState(error: result.error);
          default:
            return SignInErrorState();
        }
      },
    ).onError((e, _) {
      return SignInErrorState(error: e.toString());
    });

    emit(result);
  }

  void _signInCompleteEvent(
    SignInCompleteEvent event,
    Emitter<SignBlocState> emit,
  ) {
    emit(SignInCompleteState(userInfoData: event.userInfoData));
  }

  void _signOutEvent(
    TrySignOutEvent event,
    Emitter<SignBlocState> emit,
  ) async {
    final result = await _signOutUseCase.invoke(event.socialType).then(
      (result) {
        if (result is Success) {
          return SignOutSuccessState();
        } else if (result is Error) {
          return SignOutSignOutState(error: result.error);
        } else {
          return SignOutSignOutState();
        }
      },
    );
    emit(result);
  }
}
