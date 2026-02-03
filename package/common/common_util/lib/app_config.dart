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
    'baseServer': 'https://maeuli.com/',
    'devServer141': 'https://dev.nubiz.co.kr:11141/',
    'devServer152': 'https://dev.nubiz.co.kr:11152/',
    'devServer153': 'https://dev.nubiz.co.kr:11153/',
  };

  static String currentServerName = 'baseServer';

  static String get mainUrl =>
      (serverList[currentServerName] ?? serverList['baseServer'] ?? '') + contextPath;

  static String get imageDownloadPath =>
      '$mainUrl/home/programs/communication/down?fileKey=';

  static String get contextPath => 'townE/';
}
