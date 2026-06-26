// 이미지 선택 Cubit 상태. 취소/응답/에러를 명시적으로 구분하여 bridge handler가 정확히 응답 가능.
import 'package:common_base/cubit/base_cubit_state.dart';

abstract class ImageCubitState extends BaseCubitState {
  ImageCubitState();
}

class ImageInitialState extends ImageCubitState {}

class ImageRequestState extends ImageCubitState {}

class ImageCancelledState extends ImageCubitState {}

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
