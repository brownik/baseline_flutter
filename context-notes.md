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
