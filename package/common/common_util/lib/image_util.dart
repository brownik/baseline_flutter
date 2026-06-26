import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PickerType {
  camera('camera', name: '카메라'),
  gallery('gallery', name: '사진첩');

  const PickerType(String type, {required this.name});

  final String name;

  static PickerType getType(String type) =>
      PickerType.values.firstWhere((e) => e.name == type);
}

class ImageUtil {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> getImage(PickerType type) async {
    ImageSource imageSource;
    switch (type) {
      case PickerType.camera:
        imageSource = ImageSource.camera;
        break;
      case PickerType.gallery:
        imageSource = ImageSource.gallery;
        break;
    }
    final XFile? pickedFile = await _picker.pickImage(
      source: imageSource,
      maxHeight: 350,
      maxWidth: 350,
      imageQuality: 85,
      requestFullMetadata: false,
    );

    return pickedFile;
  }

  static Future<List<XFile>> getImages(int limit) async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      maxWidth: 350,
      maxHeight: 350,
      imageQuality: 85,
      limit: limit,
      requestFullMetadata: false,
    );

    return pickedFiles;
  }

  // Android에서 카메라 사용 중 OS가 호스트 Activity를 종료한 경우 캡처된 이미지를 복구한다.
  // FLIP5 등 메모리 부족 폴더블 기기에서 발생하는 process death 시나리오 대응.
  static Future<List<XFile>> retrieveLostCameraImages() async {
    if (!Platform.isAndroid) return const [];
    try {
      final LostDataResponse response = await _picker.retrieveLostData();
      if (response.isEmpty) return const [];
      if (response.exception != null) {
        return const [];
      }
      if (response.files != null && response.files!.isNotEmpty) {
        return response.files!;
      }
      if (response.file != null) return [response.file!];
      return const [];
    } catch (_) {
      return const [];
    }
  }

  static Future<String> stringFromXFile(XFile file) async {
    Uint8List bytes = await file.readAsBytes();
    return 'data:image/png;base64,${base64Encode(bytes)}';
  }

  static Future<File> fileFromXFile(XFile file) async => File(file.path);
}
