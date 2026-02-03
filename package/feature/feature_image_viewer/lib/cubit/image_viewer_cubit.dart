import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';
import 'package:injectable/injectable.dart';

import 'image_viewer_cubit_state.dart';

@injectable
class ImageViewerCubit extends BaseCubit<ImageViewerCubitState> {
  ImageViewerCubit() : super(ImageViewerInitialState());

  void setItemList(
    ImageViewerData items,
  ) {
    if (items.uuids.isNotEmpty) {
      emit(
        ImageViewerSuccessState(
          items: items,
          position: items.index,
        ),
      );
    } else {
      emit(ImageViewerErrorState());
    }
  }

  void setPosition(int position) {
    if (state is ImageViewerSuccessState) {
      final newState = (state as ImageViewerSuccessState).copyWith(
        position: position,
      );
      emit(newState);
    }
  }

  @override
  void dispose() {
    emit(ImageViewerInitialState());
  }
}
