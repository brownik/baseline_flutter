// 이미지 선택(카메라/갤러리) 결과를 다루는 Cubit. FLIP5 등 process death 복구 + emit 일관성 확보.
import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/util/file/attached/attached_file_data.dart';
import 'package:common_model/util/image/response/response_image_data.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/image_util.dart';
import 'package:injectable/injectable.dart';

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
      // Android에서 OS가 카메라 사용 중 Activity를 종료한 경우 직전 캡처본을 우선 복구.
      if (type == PickerType.camera) {
        final lost = await ImageUtil.retrieveLostCameraImages();
        if (lost.isNotEmpty) {
          final base64List = await Future.wait(
            lost.map((file) => ImageUtil.stringFromXFile(file)),
          );
          final restored = ResponseImageData(
            returnType: returnType,
            imageList: base64List,
          );
          emit(ImageResponseState<ResponseImageData>(data: restored));
          return restored;
        }
      }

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
              files.map((file) => ImageUtil.stringFromXFile(file)),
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

      if (result.isEmpty) {
        emit(ImageCancelledState());
        return null;
      }

      if (limit < result.length) {
        emit(ImageErrorState(error: exceedImageCount(limit)));
        return null;
      }

      final responseData = ResponseImageData(
        returnType: returnType,
        imageList: result,
      );
      emit(ImageResponseState<ResponseImageData>(data: responseData));
      return responseData;
    } catch (e, st) {
      BaseLog.debugLog('getImageWithString error: $e\n$st');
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
      if (type == PickerType.camera) {
        final lost = await ImageUtil.retrieveLostCameraImages();
        if (lost.isNotEmpty) {
          final restored = lost
              .map(
                (file) => AttachedFileData(
                  uuid: file.path,
                  fileState: FileState.ADDED.code,
                ),
              )
              .toList();
          emit(ImageResponseState<List<AttachedFileData>>(data: restored));
          return;
        }
      }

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

      if (result.isEmpty) {
        emit(ImageCancelledState());
        return;
      }

      if (result.length > limit) {
        emit(ImageErrorState(error: exceedImageCount(limit)));
      } else {
        emit(ImageResponseState<List<AttachedFileData>>(data: result));
      }
    } catch (e, st) {
      BaseLog.debugLog('getImageWithAttachedFile error: $e\n$st');
      emit(ImageErrorState(error: errorGetImage(type.name)));
    }
  }
}
