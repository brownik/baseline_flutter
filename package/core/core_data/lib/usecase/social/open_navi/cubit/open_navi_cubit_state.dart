// 길안내 앱 열기 상태
import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_resource/strings/messages.dart';

abstract class OpenNaviCubitState extends BaseCubitState {}

class OpenNaviInitialState extends OpenNaviCubitState {}

class TryOpenNaviState extends OpenNaviCubitState {}

class OpenNaviSuccessState extends OpenNaviCubitState {}

class OpenNaviErrorState extends OpenNaviCubitState {
  final String error;

  OpenNaviErrorState({this.error = commonError});

  @override
  List<Object?> get props => [error];
}
