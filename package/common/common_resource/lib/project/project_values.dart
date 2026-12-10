// 프로젝트별 고유 값 모음 (프로젝트 소유, baseline은 최초 템플릿만 제공하고 이후 갱신하지 않음)
// baseline 코드는 이 파일의 값을 urls.dart, keys.dart, AppConfig를 통해 참조한다.

// --- 스토어 / 앱 식별 ---
const String suffix = ''; // WebView UserAgent 끝에 붙는 앱 식별자
const String androidBundleId = '';
const String iOSBundleId = '';
const String appleStoreId = '';

// --- 서버 ---
// 키 이름(baseServer 등)은 Remote Config serverList, 서버 선택 뷰와 함께 쓰인다.
const Map<String, String> defaultServerList = {
  'baseServer': '',
  'devServer': '',
};
const String contextPath = ''; // 서버 URL 뒤에 붙는 경로 (예: 'townE/')
const String imageDownloadSubPath = ''; // mainUrl 뒤에 붙는 이미지 다운로드 경로

// --- 외부 서비스 키 ---
const String kakaoAppKey = '';
const String naverClientId = '';
const String naverClientSecret = '';
const String naverClientName = '';
const String naverMapClientId = '';
const String naverMapClientSecret = '';
