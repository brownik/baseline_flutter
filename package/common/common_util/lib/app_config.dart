import 'dart:io';

import 'package:common_model/common/package/package_info_data.dart';
import 'package:common_model/common/user/user_info_data.dart';
import 'package:common_resource/project/project_values.dart' as project;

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

  // 서버 목록 기본값은 project_values.dart(프로젝트 소유). Remote Config로 덮어쓸 수 있다.
  static Map<String, String> serverList = Map.of(project.defaultServerList);

  static String currentServerName = 'baseServer';

  static String get mainUrl =>
      (serverList[currentServerName] ?? serverList['baseServer'] ?? '') + contextPath;

  static String get imageDownloadPath => '$mainUrl${project.imageDownloadSubPath}';

  static String get contextPath => project.contextPath;
}
