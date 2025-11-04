import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PickerType {
  camera('camera', name: '카메라'),
  gallery('gallery', name: '사진첩');

  const PickerType(
    String type, {
    required this.name,
  });

  static Map<String, PickerType> map = {
    'camera': PickerType.camera,
    'gallery': PickerType.gallery,
  };

  final String name;
}

class ImageUtil {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> getImage(PickerType type) async {
    ImageSource imageSource;
    switch (type) {
      case PickerType.camera:
        imageSource = ImageSource.camera;
        break;
      case PickerType.gallery:
        imageSource = ImageSource.gallery;
        break;
    }
    final XFile? pickedFiles = await _picker.pickImage(
      source: imageSource,
      maxHeight: 1024,
      maxWidth: 1024,
      imageQuality: 100,
    );

    if (pickedFiles != null) {
      Uint8List bytes = await pickedFiles.readAsBytes();
      return 'data:image/png;base64,${base64Encode(bytes)}';
    } else {
      return null;
    }
  }

  static Future<List<String>> getImages(int limit) async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      maxWidth: 1024,
      maxHeight: 1024,
      limit: limit,
    );
    if (pickedFiles.isEmpty) return [];

    return await Future.wait(
      pickedFiles.map((file) async {
        final bytes = await file.readAsBytes();
        return 'data:image/png;base64,${base64Encode(bytes)}';
      }),
    );
  }
}
