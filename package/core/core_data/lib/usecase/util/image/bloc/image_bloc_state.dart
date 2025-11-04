import 'package:common_base/bloc/base_bloc_state.dart';

abstract class ImageBlocState extends BaseBlocState {
  ImageBlocState();
}

class ImageInitialState extends ImageBlocState {}

class ImageRequestState extends ImageBlocState {}

class ImageResponseState extends ImageBlocState {
  final String returnType;
  final int limit;
  final List<String> images;

  ImageResponseState({
    required this.returnType,
    required this.limit,
    required this.images,
  });

  @override
  List<Object?> get props => [
        returnType,
        limit,
        images,
      ];
}

class ImageErrorState extends ImageBlocState {
  final String typeName;

  ImageErrorState({
    required this.typeName,
  });

  @override
  List<Object?> get props => [
        typeName,
      ];
}
