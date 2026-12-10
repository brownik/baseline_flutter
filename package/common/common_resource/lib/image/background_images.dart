import 'package:cupertino_ui/cupertino_ui.dart';

class BackgroundImages {
  static getBackgroundImage(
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
    // 프로젝트 에셋(splash 등)이 아직 없을 때 에러 위젯 대신 빈 영역 표시
    errorBuilder: (_, _, _) => SizedBox(height: height, width: width),
  );

  static String bgSplash = 'assets/images/splash.png';
}
