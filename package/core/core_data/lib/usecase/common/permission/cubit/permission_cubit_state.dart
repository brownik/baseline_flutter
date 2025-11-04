import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_model/common/permission/result/result_permission_data.dart';
import 'package:common_resource/strings/messages.dart';

abstract class PermissionCubitState extends BaseCubitState {
  final ResultPermissionData? resultData;

  PermissionCubitState({
    this.resultData,
  });

  @override
  List<Object?> get props => [
        resultData,
      ];
}

class PermissionInitialState extends PermissionCubitState {}

class PermissionRequestState extends PermissionCubitState {}

class PermissionGrantedState extends PermissionCubitState {
  PermissionGrantedState({
    required super.resultData,
  });

  @override
  List<Object?> get props => [
        resultData,
      ];
}

class PermissionDeniedState extends PermissionCubitState {
  PermissionDeniedState({
    required super.resultData,
  });

  @override
  List<Object?> get props => [
        resultData,
      ];
}

class PermissionErrorState extends PermissionCubitState {
  final String error;

  PermissionErrorState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class OpenSettingsState extends PermissionCubitState {}
