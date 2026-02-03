import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';

abstract class ImageViewerCubitState extends BaseCubitState {}

class ImageViewerInitialState extends ImageViewerCubitState {}

class ImageViewerSuccessState extends ImageViewerCubitState {
  final ImageViewerData items;
  final int position;

  ImageViewerSuccessState({
    required this.items,
    this.position = 0,
  });

  ImageViewerSuccessState copyWith({
    ImageViewerData? items,
    int? position,
  }) =>
      ImageViewerSuccessState(
        items: items ?? this.items,
        position: position ?? this.position,
      );

  @override
  List<Object?> get props => [
        items,
        position,
      ];
}

class ImageViewerErrorState extends ImageViewerCubitState {}
