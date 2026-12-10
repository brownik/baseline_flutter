import 'package:cupertino_ui/cupertino_ui.dart';

class IconImages {
  static getIconImage(
    String path, {
    double? height = double.maxFinite,
    double? width = double.maxFinite,
    BoxFit fit = BoxFit.fill,
  }) => Image.asset(
    path,
    package: 'common_resource',
    height: height,
    width: width,
    fit: fit,
  );

  static String btnBackBlack = 'assets/images/btn_back_black.png';
  static String btnBackWhite = 'assets/images/btn_back_white.png';
  static String btnCloseBlack = 'assets/images/btn_close_black.png';
  static String btnCloseWhite = 'assets/images/btn_close_white.png';
  static String btnDelete = 'assets/images/btn_delete.png';
  static String btnDownload = 'assets/images/btn_download.png';
  static String icCamera = 'assets/images/ic_camera.png';
  static String icNoImage = 'assets/images/ic_no_image.png';
}
