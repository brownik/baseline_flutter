import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_resource/strings/messages.dart';

abstract class OpenMapCubitState extends BaseCubitState {}

class OpenMapInitialState extends OpenMapCubitState {}

class TryOpenMapState extends OpenMapCubitState {}

class OpenMapSuccessState extends OpenMapCubitState {}

class OpenMapErrorState extends OpenMapCubitState {
  final String error;

  OpenMapErrorState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
