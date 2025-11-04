import 'package:flutter/cupertino.dart';

class IconImages {
  static getIconImage(
    String path, {
    double? height = double.maxFinite,
    double? width = double.maxFinite,
    BoxFit fit = BoxFit.fill,
  }) =>
      Image.asset(
        path,
        package: 'common_resource',
        height: height,
        width: width,
        fit: fit,
      );

  static String icNoImage = 'assets/images/ic_no_image.png';
  static String btnDownload = 'assets/images/btn_download.png';
  static String btnBack = 'assets/images/btn_back.png';
  static String btnDelete = 'assets/images/btn_delete.png';
  static String btnCloseBlack= 'assets/images/btn_close_black.png';
  static String btnCloseWhite= 'assets/images/btn_close_white.png';
}
