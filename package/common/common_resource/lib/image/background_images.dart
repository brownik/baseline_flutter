import 'package:flutter/cupertino.dart';

class BackgroundImages {
  static getBackgroundImage(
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

  static String bgSplash = 'assets/images/splash.png';
}
