# baseline 최신화 컨텍스트 노트

## 점검 결과 (2026-12-10)
- 로컬 Flutter 3.50.2 / Xcode 26.0.1. baseline은 AGP 8.10.1 / Gradle 8.12 / Kotlin 2.2.21이라 Flutter 3.50 최소 요건(AGP ≥ 9.1.1, Gradle ≥ 9.3.1, KGP ≥ 2.4.10)에 미달 → 빌드 불가 상태.
- 같은 날 dobanjang, donggucollect, maeul-e가 개별 최신화됨. dobanjang의 checklist.md / context-notes.md를 기준 자료로 사용한다.
- iOS: PrivacyInfo.xcprivacy 없음, UIScene 미적용(iOS 27 SDK 빌드 시 실행 불가), SPM 원격 패키지 사용(Firebase/Kakao/Naver).
- git: iOS xcodeproj, Podfile, Info.plist, .gitignore 등이 추적되지 않음 → baseline을 clone한 프로젝트에 iOS 프로젝트가 전달되지 않는 문제.
- release 서명 비밀번호가 build.gradle.kts에 하드코딩되어 있었음. brownik 원격(github.com/brownik/baseline_flutter)의 main(b3a28f5, 2026-02-03)에 이미 push된 상태. origin(사내 GitLab) main에는 없음.
- 미커밋 작업: 메모리에 기록된 알려진 버그(maeul_e import, ReceiveBridgeKey orElse, sendBridge JSON, FCM NPE, Splash side effect, restartApp Future, contextPath) 수정분. 단 splash_bloc이 maeul-e의 `androidBundleId`/`iOSBundleId` 상수를 참조해 analyze 에러 2건.

## 결정 사항
- 형제 프로젝트에서 이미 내린 결정(AGP 9, inappwebview beta, material_ui 전환, key.properties 분리)은 baseline에도 동일 적용한다.
- 생성 파일(*.g.dart, di.config.dart, di.module.dart)은 형제 프로젝트와 동일하게 git에 추적하지 않는다.
- .bkit/(도구 상태)은 추적하지 않는다.

### Android (2026-12-10)
- maeul-e와 같은 KSP 2.3.15를 유지하고, dobanjang처럼 내장 Kotlin(builtInKotlin=true)을 켰다. maeul-e가 false인 이유(flutter_naver_map)는 baseline에 해당 없음.
- dataBinding은 `<layout>` 파일이 없지만 BaseFragment/BaseDialogFragment가 ViewDataBinding을 기반 타입으로 써서 유지.
- Firebase BoM은 같은 메이저 최신 34.19.0 (35는 메이저 변경이라 보류). Kakao Android SDK 2.26.0.
- release 서명: android/key.properties(git 제외)로 분리. 이 맥에는 기존 값으로 key.properties를 만들어 두었다. 비밀번호는 GitHub에 push된 히스토리에 남아 있으므로 저장소 공개 여부 확인과 keystore 비밀번호 변경을 검토해야 한다 (keystore 파일 자체는 brownik/main 트리에 없음을 확인).
- requestLegacyExternalStorage 제거: Android 10의 레거시 fallback은 WRITE 권한(maxSdk 28)이 없어 원래 동작하지 않는다. MediaStore 경로가 기본.
- 블루투스: PermissionUtil이 API 31+에서 BLUETOOTH_SCAN/CONNECT를 요청하지만 Manifest에 없음. baseline 공통으로 넣으면 모든 앱에 권한이 노출돼서 Manifest에 안내 주석만 남겼다.

### backport 잔여 문제 (2026-12-10)
- maeul-e에서 가져온 Android/iOS 채널 코드가 maeul-e 모델 경로·필드를 참조해 Android/iOS 모두 컴파일 실패 상태였다 (기존 HEAD도 빌드 불가).
- openNavi(카카오내비)는 Dart의 OpenNaviData에 socialType이 없고 호출하는 곳도 없어 미완성 기능. 네이티브 컴파일만 맞췄다 (maeul-e도 동일).

### iOS (2026-12-10)
- restart_app 1.10.2는 UIScene을 지원한다. 커스텀 viewControllerInstaller를 제거하고 registerPlugins 콜백에서 새 engine.binaryMessenger로 채널을 재등록한다 (window 선택은 플러그인 기본 로직이 scene 기준으로 처리).
- AppDelegate가 처리하던 openURL(네이버/카카오)은 SceneDelegate로 이동. 처리하지 않은 URL은 super로 넘겨 app_links가 받는다.
- SPM: 카카오/네이버 branch 추적 → upToNextMajor 고정. 네이버 5.2부터 initialize에 값을 직접 넘겨야 해서 Info.plist Nid* 값을 읽도록 변경 (기존 코드는 빈 문자열 하드코딩).
- Flutter 플러그인용 SPM은 이 맥의 flutter config에서 꺼져 있어 CocoaPods로 빌드된다 (전역 설정이라 건드리지 않음).

### Flutter / git (2026-12-10)
- pubspec.lock, 생성 파일(*.g.dart, di.config.dart, di.module.dart)은 형제 프로젝트와 같이 추적하지 않는다.
- docs/ 4개 문서는 실제 코드와 다른 자동 생성 문서(예: Flutter 3.24, 존재하지 않는 flavor, Component 1~400 반복)라 git 추적에서 제외했다. 파일은 그대로 있음.
- 브랜치: 로컬은 master, 원격(origin, brownik)은 main. origin/main은 README만 있는 Initial commit(a518676)이고 master와 공통 조상이 없다. push 전략은 사용자 결정 필요.
- 남은 analyze warning 19건(미사용 import/필드)은 기존 코드라 수정하지 않았다.

### 검증 (2026-12-10)
- flutter analyze 에러 0, deprecated 0.
- Android debug/release APK: targetSdk 36, zipalign 16KB 검증 통과, key.properties 서명 확인.
- iOS: flutter build ios --no-codesign 통과.
- scratchpad에 fresh clone → rename_project.sh(test_app, kr.co.example.testapp) → build_runner → Android/iOS 빌드 통과 (google-services.json package_name만 검증용으로 수정).

## 하위 프로젝트 점검 (2026-12-10)
목표: baseline 업데이트를 하위 프로젝트가 git pull/merge로 받되, 프로젝트 고유 기능·키는 유지.

### 대상
- baseline 계열: maeul-e, dobanjang, donggucollect, nudesk, dongdong_e
- 대상 아님(독립 구조): suwoncare(자체 구조), cheonan-ae(빈 템플릿, git 아님), treemap-flutter(자체 구조), depth_api(네이티브 플러그인)

### git 관계
- nudesk만 baseline과 이력 공유(merge-base 724822e). 나머지 4개는 공통 조상 없음. donggucollect·dobanjang·dongdong_e는 baseline git 이력보다 먼저 생성됨.
- maeul-e, nudesk는 iOS xcodeproj 등이 untracked (baseline이 겪은 문제와 동일).
- dobanjang은 점검 중에도 다른 세션이 커밋 중이었음 → 작업 시 충돌 주의.

### 공통 원인
1. 프로젝트 고유 기능이 공통 파일에 직접 섞임: main_web_screen.dart(300~400줄 차이), receive/send_bridge_key, router_util, di.dart, router_data, common_service/repository, 네이티브 SocialChannel·FirebaseChannel·FirebaseUtil·AppDelegate·MainActivity.
2. 고유 값이 6~8개 파일에 흩어짐: build.gradle, strings.xml, Info.plist, pbxproj, keys.dart, urls.dart, app_config.dart, KakaoUtil.swift, FCMService.kt, NotificationUtil.kt 등.
3. Kotlin 패키지 경로가 프로젝트마다 다름 → 네이티브 파일 경로·import가 전부 달라짐.
4. 웹/서버 계약이 프로젝트마다 다름: 로그인 브리지 키(login/logout vs signIn/signOut), 소셜 타입(naver vs N), 공유(kakaoShare vs shareSns), postMessage 형식(Map 문자열 vs JSON 객체, maeul-e), CommonApiData 스키마, LocationData lat/lng 타입.
5. 빌드 체계 차이: donggucollect·dongdong_e Groovy gradle, kapt/KSP 혼재, melos 6/7.

### baseline 자체 버그 (코드로 확인함)
- sign_in/sign_out_use_case가 type.name("naver")을 보내는데 네이티브는 "N"/"K" 분기 → 소셜 로그인 항상 실패.
- iOS AnyCodable.toJsonObject()가 중첩 함수로 감싸져 아무 값도 반환하지 않음.
- Android NaverUtil의 errorCode.toInt() → 문자열 에러 코드에서 NumberFormatException 가능.
- background_images.bgSplash가 참조하는 assets/images/splash.png 파일 없음.

### baseline으로 가져올 후보
- maeul-e: App Link/Universal Link(AppLinkForwarderActivity, FlutterDeepLinkingEnabled=false), Install Referrer(선택 기능), Naver 에러 매핑(Android/iOS), base_screen _didBind 가드, getInitialLink try/catch
- 여러 프로젝트: custom_bloc_observer onError 로깅, Dart openNavi 연결(baseline은 네이티브만 있음)
- donggucollect: PrivacyInfo 추적/수집 키 명시

### 프로젝트별 정리 필요 (발견)
- 평문 서명 비밀번호 git 추적: maeul-e, dongdong_e, nudesk
- dongdong_e: FCMService manifest 미등록(추정), README가 무관한 문서로 덮어써짐(미커밋), 네이버 지도 키 두 곳 불일치
- donggucollect·dobanjang: debug AndroidManifest가 구 main manifest 전체 사본 → 정리한 권한이 debug에 재병합
- nudesk: iOSBundleId 오타(helpdes), Info.plist에 dobanjang URLName 잔재, Google URL scheme 값이 API key로 보임

## 소스 점검과 실행 검증 (2026-12-10)
- 이전 단계는 빌드만 확인하고 실행하지 않아 splash 회귀(2a8dbfa)를 놓쳤다. 이후 수정은 에뮬레이터(doran_test, API 35 google_apis)에서 실제 실행으로 확인한다. iOS 시뮬레이터는 FCM 토큰이 없어 splash 토큰 단계에서 멈추므로 Android 에뮬레이터로 메인 진입을 확인한다.
- 연결된 실기기(R3CR90SM3MR)는 사용자 기기라 사용하지 않았다.
- 실행 확인 결과 baseline은 이번 수정 전까지 실행 즉시 멈추거나(splash) 크래시(Remote Config, MainWebScreen provider)하는 상태였다.
- 리뷰 결과 전체는 review-findings.md에 우선순위별로 정리했다.
- 정책 조사 핵심 일정: Play 메모리·DEX 2027-02-15, 위치 권한 개정 2027-01-27, Zero-Tap 복원·대화면 Tier 3·Apple iOS 27 SDK 2027-04, Android API 37 target 2027-08.

### 웹 계약은 변경하지 않는다 (2026-12-10, 사용자 확인)
- 브리지 형식(web→app 응답, app→web postMessage)과 저장소 값 타입은 모든 하위 프로젝트에서 동일하고 운영 중인 웹이 의존한다.
- 2a8dbfa에서 sendBridge를 JSON 객체 postMessage로 바꿨던 것을 되돌렸다 (5개 프로젝트 모두 `postMessage("${data.toString()}")`).
- baseline 수정 시 웹으로 나가는 형식, 브리지 key 이름, 응답 형태를 바꾸지 않는다. 바꿔야 하면 하위 프로젝트 코드와 대조하고 사용자에게 먼저 확인한다.

### 브리지 key·data model은 프로젝트 소유 (2026-12-10, 사용자 결정)
- 웹↔앱 브리지(ReceiveBridgeKey/SendBridgeKey, 웹과 주고받는 data model, key별 handler)는 프로젝트마다 조금씩 다르므로 프로젝트 기준으로 둔다.
- baseline은 앱 내부(Dart↔네이티브 채널, 네이티브 기능, WebView 골격, 공통 UI/유틸)를 소유하고, 기능 결과를 baseline 모델로 제공한다.
- 프로젝트 handler가 baseline 결과를 자기 웹 형식으로 변환한다 (adapter). 예: 로그인 결과 → dongdong_e는 `login` key + snsType/snsId.
- baseline에는 브리지 파일의 기본 템플릿만 두고, 새 프로젝트 생성 시 복사 후에는 baseline이 갱신하지 않는다.
- 현재 baseline의 브리지 코드(main_web_screen switch, bridge key enum, 웹용 모델)를 고치는 P1 수정은 "기본 템플릿"에 대한 수정으로 본다. 하위 프로젝트에 자동 전파되지 않는다.

### splash도 프로젝트 소유 (2026-12-10, 사용자 결정)
- splash 흐름은 프로젝트마다 다르다 (dobanjang 설정 이동/토큰 실패 진행, maeul-e Install Referrer, dongdong_e 자동 로그인, nudesk 서버 파싱).
- baseline은 단계별 use case(패키지 정보, 서버 정보, 업데이트 확인, 권한, 토큰)를 제공하고, 단계 조합은 프로젝트 splash가 정한다. baseline splash는 기본 템플릿.
- 제안(사용자 확인 대기): lib/ 전체(main, splash, router, di, 브리지 handler)를 프로젝트 소유 앱 껍데기로, package/와 네이티브 공통 코드를 baseline 소유로 나눈다.

### 흐름 변경 결정 (2026-12-10, 사용자 결정)
- 메인 URL 뒤로가기: 의도대로 수정 (메인 URL에서는 히스토리가 있어도 종료 안내). 모든 하위 프로젝트의 뒤로가기 동작이 바뀐다.
- Flutter 자동 딥링크: iOS/Android 모두 끔. donggucollect·nudesk·dongdong_e는 true였으므로 적용 시 딥링크 동작 확인 필요.
- 상태바: 상태바 영역을 직접 칠하고 웹 상단 배경색(theme-color → 상단 요소 → body)에 맞춰 아이콘 색 자동. Android 14 이하에서 보이던 검은 상태바가 웹 색으로 바뀐다.
- 권한 재요청: 앱의 자체 차단 제거, OS가 판단. 한 번 거부한 사용자에게 다시 시스템 다이얼로그가 뜬다.
- 흐름이 바뀌어 보류한 것: FirebaseErrorState emit, 카카오톡 로그인 취소 후 계정 로그인 재진입, FCM 알림 탭 데이터 전달, SubWebDialog window.close, Android 9 다운로드 권한, usesCleartextTraffic.

### 구현 메모
- BaseWebScreen의 _controller는 onWebViewCreated에서 UA 조회를 await한 뒤 할당된다. 빠른 페이지는 onLoadStop이 먼저 올 수 있으므로 콜백이 넘겨주는 controller를 쓴다. (addJavaScriptHandler도 같은 이유로 초기 로드 중 브리지 호출을 놓칠 수 있음 — review-findings 항목)
- Info.plist는 plutil로 수정하면 파일 전체가 재포맷되므로 텍스트로 수정한다.

### 2차 사용자 결정 반영 (2026-12-10)
- FCM 토큰 실패: splash는 진행, 메인 진입 후 백그라운드 재시도. appConfig는 조용히 재요청(5초), getFcmToken/로그인은 재요청 실패 시 에러 다이얼로그. 재요청 로직은 baseline FirebaseCubit.ensureFcmToken.
- 카카오톡 로그인 취소: 계정 로그인으로 넘기지 않음 (그 외 실패는 기존처럼 fallback).
- 알림 탭: native 보관(NotificationTapStore) + Dart pull(getNotificationTap) + 실행 중 신호. 템플릿은 SendBridgeKey.notificationTap으로 웹 전달. 각 프로젝트 웹에 수신 처리 추가 필요(새 계약).
- window.close: SubWebDialog 닫음 (NICE 결과 읽는 중에는 무시).
- Android 9 다운로드: PermissionType.storage (Android 9 이하만 WRITE, 그 외 즉시 허용).
- http: 기본 차단. Android network_security_config.xml(프로젝트 소유), iOS ATS_EXCEPTION_DOMAINS(Project.xcconfig → 빌드 단계 스크립트). Android WebView도 cleartext 설정을 따르므로 프로젝트 적용 시 웹의 http 리소스 확인 필요.
- 작업 중 발견해 고친 것: WebView controller/브리지 handler 등록이 UA 조회 await 뒤라 초기 브리지 호출·sendBridge 유실 가능 → 순서 변경. 템플릿 초기 처리가 about:blank에서 실행되던 문제. KSP 증분 캐시 오류 → ksp.incremental=false.

## 이력 정리와 하위 프로젝트 이관 (2026-12-10)
- GitHub(brownik/baseline_flutter)이 공개 저장소라 이력 정리: git filter-repo로 keystore 비밀번호 문자열을 ***REMOVED***로 치환, google-services.json/GoogleService-Info.plist를 전 이력에서 제거하고 .gitignore. GitHub에 force push(main, 태그). 정리 전 전체 백업: ~/Desktop/project/flutter/_baseline_backup/*.bundle
- 이미 공개됐던 비밀번호는 이력 정리로 회수되지 않으므로 keystore 비밀번호 변경 권장. 사내 GitLab(.242) 저장소에는 옛 이력이 남아 있음(제거 예정).
- 원본은 GitHub, 사내 GitLab(.245)이 pull mirror로 따라가는 구조로 결정 (.245 설정은 사용자 작업 대기).
- dobanjang, donggucollect: 각 repo baseline-sync 브랜치에서 이관 완료. 이력 정리 후 이관 merge 커밋을 같은 tree로 새 이력에 재연결(commit-tree). 이후 baseline 커밋 2회를 일반 merge로 반영해 동기화 흐름 확인.
- 발견해 고친 것: 프로젝트 provider 계약 타입(List<BlocProvider> → List<SingleChildWidget>, 타입 추론 문제로 ProviderNotFound), baseline 작업 문서가 프로젝트 checklist/context-notes와 이름 충돌 → docs/baseline/으로 이동, README.md merge=ours.
- 루트 pubspec.yaml은 프로젝트도 의존성을 추가하는 공유 파일이라 같은 위치 추가 시 충돌이 날 수 있음(1회 발생, 둘 다 유지로 해결).
- 이관 에이전트가 제안한 baseline 보강 후보: project.properties UTF-8 읽기, 앱 namespace를 project.properties로, iOS TARGETED_DEVICE_FAMILY xcconfig화, iOS 다운로드 공유 시트 옵션, 색상 hook, ServerListData devServer 문자열 형식 허용, PreferencesCubit 실패 문구 전달, EXTRA_URL_SCHEME 빈 값 처리.
- (2026-12-11) maeul-e, dongdong_e 이관에서 나온 baseline 보강: BaseWebScreen에 `appendAppUserAgent`(기본 true, false면 기본 UA 그대로(설정은 생성 후 적용. initialSettings로 넣으면 Android 당겨서 새로고침이 안 됨). dongdong_e 배포본이 UA를 바꾸지 않음)와 `enablePullToRefresh`(maeul-e 배포본에 있던 당겨서 새로고침) 추가. 사용자 결정으로 공통 기능(기본 true). 기본값은 기존 동작 그대로.
- (2026-12-14) 사내망 판단용 Remote Config(insideNetwork) 조회 실패 시 NetworkErrorState(토스트 "RemoteConfig 정보 초기화 중 에러") 대신 외부망으로 처리. 일반 사용자에게 내부 오류 토스트가 노출돼 동구라미 온 iOS 리뷰("RemoteConfig 경고창")로 지적됨.
- (2026-12-14) iOS Info.plist에 CFBundleLocalizations(ko) 추가. ko.lproj가 없는 앱(maeul-e, dobanjang)이 App Store에 언어 '영어'로만 표시됨(주간점검 지적).
- (2026-12-14) 사내망(Inside) 상태에서 앱이 백그라운드일 때 들어오는 wifi 꺼짐 이벤트는 무시. 삼성 기기가 백그라운드 앱 네트워크를 끊어 카카오 로그인(Custom Tab) 복귀 전에 restartApp이 실행되고 로그인 결과가 사라짐(이관 전부터 있던 동작, 사내망에서만 발생).
- (2026-12-14) 메인 프레임 네트워크 오류(연결 끊김, DNS, 시간 초과, SSL 실패 등) 시 WebView 기본 오류 페이지 대신 앱 안내 화면(다시 시도 버튼)을 덮음. showNetworkErrorView(기본 true)·networkErrorView로 프로젝트 조정 가능. 동구라미 온 '흰 화면' 리뷰 대응.
- (2026-12-14) Crashlytics Run Script가 flutter build ipa의 Swift 패키지 경로(build/ios/SourcePackages)도 찾도록 수정. DerivedData를 지운 뒤 아카이브가 'Crashlytics/run: No such file'로 실패.
