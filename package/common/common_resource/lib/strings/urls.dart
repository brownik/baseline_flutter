// 스토어 링크 (값은 project/project_values.dart에서 프로젝트가 관리)
import '../project/project_values.dart';

export '../project/project_values.dart'
    show suffix, androidBundleId, iOSBundleId, appleStoreId;

const String appLinkAndroid = 'market://details?id=$androidBundleId';
const String appLinkIOS = 'https://apps.apple.com/app/id$appleStoreId';
const String kakaoAppLink = 'market://details?id=com.kakao.talk';
