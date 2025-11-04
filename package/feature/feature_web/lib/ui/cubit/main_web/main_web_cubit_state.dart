import 'package:common_base/cubit/base_cubit_state.dart';

abstract class MainWebCubitState extends BaseCubitState {}

class MainWebInitialState extends MainWebCubitState {
  final int progress;

  MainWebInitialState({
    this.progress = 0,
  });

  @override
  List<Object?> get props => [
        progress,
      ];
}

class MainWebLoadStopState extends MainWebCubitState {}

class MainWebErrorState extends MainWebCubitState {}
