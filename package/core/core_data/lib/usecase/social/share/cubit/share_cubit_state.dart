import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_resource/strings/messages.dart';

abstract class ShareCubitState extends BaseCubitState {}

class ShareInitialState extends ShareCubitState {}

class TryShareState extends ShareCubitState {}

class ShareSuccessState extends ShareCubitState {}

class ShareErrorState extends ShareCubitState {
  final String error;

  ShareErrorState({
    this.error = commonError,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
