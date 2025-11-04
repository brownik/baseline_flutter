import 'package:common_base/cubit/base_cubit_state.dart';

abstract class SubWebCubitState extends BaseCubitState {}

class SubWebLoadState extends SubWebCubitState {
  final int progress;

  SubWebLoadState({
    this.progress = 0,
  });

  @override
  List<Object?> get props => [
        progress,
      ];
}

class SubWebLoadStopState extends SubWebCubitState {}

class SubWebErrorState extends SubWebCubitState {}
