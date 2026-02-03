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
      imageQuality: 100,
    );

    return pickedFile;
  }

  static Future<List<XFile>> getImages(int limit) async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      maxWidth: 350,
      maxHeight: 350,
      limit: limit,
    );

    return pickedFiles;
  }

  static Future<String> stringFromXFile(XFile file) async {
    Uint8List bytes = await file.readAsBytes();
    return 'data:image/png;base64,${base64Encode(bytes)}';
  }

  static Future<File> fileFromXFile(XFile file) async => File(file.path);
}
