import 'dart:io';

import 'package:common_model/common/package/package_info_data.dart';
import 'package:common_model/common/user/user_info_data.dart';

class AppConfig {
  static late PackageInfoData packageInfo;

  static String get os {
    if (Platform.isAndroid) {
      return 'Android';
    } else if (Platform.isIOS) {
      return 'iOS';
    } else {
      return '';
    }
  }

  static String token = '';

  static UserInfoData? userInfo;

  // // FIXME 서버 확인
  static Map<String, String> serverList = {
    'baseServer': '',
    'devServer': '',
  };

  static String currentServerName = 'baseServer';

  static String get mainUrl =>
      (serverList[currentServerName] ?? serverList['baseServer'] ?? '') + contextPath;

  // FIXME: 프로젝트별로 채워야 할 경로. baseline에서는 빈 문자열.
  static String get imageDownloadPath => '$mainUrl';

  // FIXME: 프로젝트별 context path. baseline에서는 빈 문자열.
  static String get contextPath => '';
}
