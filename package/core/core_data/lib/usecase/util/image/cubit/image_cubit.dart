import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/util/file/attached/attached_file_data.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/image_util.dart';
import 'package:injectable/injectable.dart';
import 'package:common_model/util/image/response/response_image_data.dart';

import 'image_cubit_state.dart';

@injectable
class ImageCubit extends BaseCubit<ImageCubitState> {
  ImageCubit() : super(ImageInitialState());

  Future<ResponseImageData?> getImageWithString({
    required PickerType type,
    int limit = 1,
    String returnType = '',
  }) async {
    emit(ImageRequestState());
    try {
      List<String> result = [];
      switch (type) {
        case PickerType.camera:
          final file = await ImageUtil.getImage(type);
          if (file != null) {
            result.add(await ImageUtil.stringFromXFile(file));
          }
          break;
        case PickerType.gallery:
          List<String> images = [];
          if (limit >= 2) {
            final files = await ImageUtil.getImages(limit);
            images = await Future.wait(
              files.map((file) async {
                return ImageUtil.stringFromXFile(file);
              }),
            );
          } else {
            final file = await ImageUtil.getImage(type);
            if (file != null) {
              images.add(await ImageUtil.stringFromXFile(file));
            }
          }
          result.addAll(images);
          break;
      }

      ResponseImageData? responseData;

      if (result.isEmpty) {
      } else if (limit < result.length) {
        ImageErrorState(error: exceedImageCount(limit));
      } else {
        responseData = ResponseImageData(
          returnType: returnType,
          imageList: result,
        );
      }
      emit(ImageResponseState());
      return responseData;
    } catch (e) {
      BaseLog.debugLog(e);
      emit(ImageErrorState(error: errorGetImage(type.name)));
      return null;
    }
  }

  Future<void> getImageWithAttachedFile({
    required PickerType type,
    int limit = 1,
  }) async {
    emit(ImageRequestState());
    try {
      List<AttachedFileData> result = [];
      switch (type) {
        case PickerType.camera:
          final file = await ImageUtil.getImage(type);
          if (file != null) {
            result.add(
              AttachedFileData(
                uuid: file.path,
                fileState: FileState.ADDED.code,
              ),
            );
          }
          break;
        case PickerType.gallery:
          List<AttachedFileData> images = [];
          if (limit >= 2) {
            final files = await ImageUtil.getImages(limit);
            images = await Future.wait(
              files.map((file) async {
                return AttachedFileData(
                  uuid: file.path,
                  fileState: FileState.ADDED.code,
                );
              }),
            );
          } else {
            final file = await ImageUtil.getImage(type);
            if (file != null) {
              images.add(
                AttachedFileData(
                  uuid: file.path,
                  fileState: FileState.ADDED.code,
                ),
              );
            }
          }
          result.addAll(images);
          break;
      }

      if (result.length > limit) {
        emit(ImageErrorState(error: exceedImageCount(limit)));
      } else {
        emit(ImageResponseState<List<AttachedFileData>>(data: result));
      }
    } catch (e) {
      BaseLog.debugLog(e);
      emit(ImageErrorState(error: errorGetImage(type.name)));
    }
  }
}
