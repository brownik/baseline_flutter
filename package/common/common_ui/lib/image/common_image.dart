import 'dart:io';

import 'package:common_resource/image/icon_images.dart';
import 'package:common_ui/etc/common_progress_indicator.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:material_ui/material_ui.dart';

Widget shimmerImage({
  bool isLoaded = false,
}) =>
    isLoaded
        ? LayoutBuilder(
            builder: (_, constraints) => FadeShimmer(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              fadeTheme: FadeTheme.dark,
            ),
          )
        : SizedBox.shrink();

Image networkImage({
  required String url,
  BoxFit? fit,
  Function(bool)? isLoaded,
}) =>
    Image.network(
      url,
      fit: fit ?? BoxFit.contain,
      height: double.infinity,
      width: double.infinity,
      loadingBuilder: (_, child, progress) {
        isLoaded?.call(progress == null);
        return progress == null ? child : imageLoadingBuilder();
      },
      errorBuilder: (_, __, ___) => errorImage(),
    );

Image fileImage({
  required File file,
  BoxFit? fit,
}) =>
    Image.file(
      file,
      fit: fit ?? BoxFit.contain,
      errorBuilder: (_, __, ___) => errorImage(),
    );

Image errorImage({
  double? width,
  double? height,
}) =>
    IconImages.getIconImage(
      width: width,
      height: height,
      IconImages.icNoImage,
      fit: BoxFit.contain,
    );

Future<void> showSelectPickerDialog(
  BuildContext context, {
  required VoidCallback cameraCallback,
  required VoidCallback galleryCallback,
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: CommonText('카메라'),
                onTap: () {
                  Navigator.of(context).pop();
                  cameraCallback.call();
                },
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: CommonText('사진첩'),
                onTap: () {
                  Navigator.of(context).pop();
                  galleryCallback.call();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
