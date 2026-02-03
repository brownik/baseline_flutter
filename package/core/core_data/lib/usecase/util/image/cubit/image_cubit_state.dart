import 'package:common_base/cubit/base_cubit_state.dart';

abstract class ImageCubitState extends BaseCubitState {
  ImageCubitState();
}

class ImageInitialState extends ImageCubitState {}

class ImageRequestState extends ImageCubitState {}

class ImageResponseState<T> extends ImageCubitState {
  final T? data;

  ImageResponseState({this.data});

  @override
  List<Object?> get props => [data];
}

class ImageErrorState extends ImageCubitState {
  final String? error;

  ImageErrorState({this.error});

  @override
  List<Object?> get props => [error];
}
