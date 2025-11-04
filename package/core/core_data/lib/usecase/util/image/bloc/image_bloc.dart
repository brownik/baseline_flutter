import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/image_util.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'image_bloc_event.dart';
import 'image_bloc_state.dart';

@lazySingleton
class ImageBloc extends BaseBloc<ImageBlocEvent, ImageBlocState> {
  ImageBloc() : super(ImageInitialState()) {
    on<GetImageEvent>(_getImageEvent);
  }

  Future<void> _getImageEvent(
    GetImageEvent event,
    Emitter<ImageBlocState> emit,
  ) async {
    emit(ImageRequestState());
    try {
      List<String> _images = [];
      switch (event.type) {
        case PickerType.camera:
          final image = await ImageUtil.getImage(event.type);
          if (image != null) {
            _images.add(image);
          }
          break;
        case PickerType.gallery:
          List<String> images = [];
          if (event.limit >= 2) {
            images = await ImageUtil.getImages(event.limit);
          } else {
            final image = await ImageUtil.getImage(event.type);
            if (image != null) {
              images.add(image);
            }
          }
          _images.addAll(images);
          break;
      }
      if (_images.isNotEmpty) {
        emit(
          ImageResponseState(
            returnType: event.returnType,
            limit: event.limit,
            images: _images,
          ),
        );
      }
    } catch (e) {
      BaseLog.debugLog(e);
      emit(
        ImageErrorState(
          typeName: event.type.name,
        ),
      );
    }
  }
}
