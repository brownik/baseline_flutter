import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/common/user/user_info_data.dart';
import 'package:common_resource/strings/messages.dart';

abstract class SignCubitState extends BaseCubitState {}

class SignInitialState extends SignCubitState {}

class SignRequestState extends SignCubitState {}

class SignInSuccessState extends SignCubitState {}

class SignOutSuccessState extends SignCubitState {}

class SignErrorState extends SignCubitState {
  final String error;

  SignErrorState({this.error = commonError});

  @override
  List<Object?> get props => [error];
}
