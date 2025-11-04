import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_resource/strings/messages.dart';

abstract class OpenExternalLinkCubitState extends BaseCubitState {}

class OpenExternalLinkInitialState extends OpenExternalLinkCubitState {}

class TryOpenExternalLinkState extends OpenExternalLinkCubitState {}

class OpenExternalLinkSuccessState extends OpenExternalLinkCubitState {}

class OpenExternalLinkErrorState extends OpenExternalLinkCubitState {
  final String error;

  OpenExternalLinkErrorState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
