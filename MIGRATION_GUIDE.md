# 기존 프로젝트를 baseline 구조로 옮기는 가이드 (1회 이관)

이관 후에는 `./sync_from_baseline.sh`(1번 Merge 선택. Rebase는 이관 merge 이력과 맞지 않아 쓰지 않는다)만으로 baseline 업데이트를 받는다. 구조 기준은 `STRUCTURE_STANDARD.md`.

## 절대 원칙
1. **웹 브리지는 바꾸지 않는다.** ReceiveBridgeKey/SendBridgeKey의 key 값, 웹이 보내는 data 해석, handler의 응답(값·형태·null 여부), 웹으로 보내는 postMessage 형식과 내용, handler 안의 다이얼로그·토스트·화면 이동 같은 부수 동작을 모두 이관 전과 동일하게 유지한다. baseline API가 달라 결과가 달라지면 프로젝트 쪽 adapter 코드로 이전 결과를 재현한다.
2. **배포된 식별자는 바꾸지 않는다.** applicationId, 앱 모듈 namespace, manifest 컴포넌트 클래스 이름(MainActivity 등), iOS 번들 ID, URL scheme, 서버 URL, 키.
3. 그 밖에 동작이 달라지는 곳은 모두 기록해 보고한다 (baseline 개선으로 의도적으로 바뀌는 것 포함).

## 준비
```bash
git switch -c baseline-sync                      # 기존 작업 브랜치에서 분기
git remote add upstream https://github.com/brownik/baseline_flutter.git   # baseline 원본(공개 저장소)
git fetch upstream
git config merge.ours.driver true
git merge -s ours --no-commit --allow-unrelated-histories upstream/main   # 이력 연결(1회)
git checkout upstream/main -- .                   # baseline 파일로 덮어씀 (프로젝트 내용은 아래에서 다시 얹음)
```
이 시점부터 작업 트리는 "baseline + 프로젝트 전용 파일(baseline에 없는 경로)" 상태다. 아래 항목을 프로젝트 소유 위치로 옮긴 뒤 하나의 merge 커밋으로 마무리한다. 원래 프로젝트 내용은 `git show HEAD:<path>`(이관 전 커밋)로 참고한다.

## 옮길 위치
| 이관 전 위치 | 이관 후 위치 (프로젝트 소유) |
|---|---|
| `package/feature/feature_web/lib/ui/main_web_screen.dart`, `util/receive_bridge_key.dart`, `util/send_bridge_key.dart` | `lib/project/main_web/` |
| `lib/ui/splash/**` | `lib/project/splash/` |
| `lib/main.dart`의 프로젝트 차이 (글자 크기 고정, 추가 전역 provider) | `lib/project/project_app.dart` |
| `lib/util/router_util.dart`의 프로젝트 라우트·메인 웹 추가 provider | `lib/project/project_routes.dart` (경로 상수도 lib/project로, 공유 enum RouterData에 추가하지 않음) |
| `lib/injection/di.dart`의 프로젝트 패키지 모듈 | `lib/project/injection/project_di.dart` |
| `common_util/app_config.dart`, `common_resource/strings/urls.dart`, `keys.dart`의 값 | `package/common/common_resource/lib/project/project_values.dart` |
| AppConfig에 프로젝트가 추가한 필드·함수 (apiPath, autoLogin 등) | `lib/project/` 또는 프로젝트 전용 패키지 |
| 공유 패키지(core_data, core_network, common_model 등)에 프로젝트가 넣은 기능 (프로젝트 API, SignBloc 같은 이전 클래스) | 프로젝트 전용 패키지(`package/feature/feature_<이름>`) 또는 `lib/project/` |
| build.gradle의 applicationId, version, 앱 이름 / strings.xml의 키 | `android/project.properties` |
| 서명 | `android/key.properties` (git 제외) |
| network_security_config, http 허용 도메인 | `android/app/src/main/res/xml/network_security_config.xml` |
| pbxproj 번들 ID·팀, Info.plist의 표시 이름·URL scheme·카카오/네이버 키, ATS 예외 도메인 | `ios/Flutter/Project.xcconfig` |
| entitlements | `ios/Runner/Runner.entitlements` |
| 아이콘, 스플래시 이미지, 색상, Firebase 설정 파일 | 같은 경로에 프로젝트 파일 유지 (baseline이 바꾸지 않음) |

## 네이티브
- **Android 앱 모듈**: namespace와 Kotlin 패키지는 이관 전 그대로. `MainApplication`, `MainActivity : BaselineActivity`, `FCMService : BaselineMessagingService`만 남기고 manifest의 컴포넌트 이름이 이관 전과 같은지 확인한다. 공통 코드(channel, util, model 등)는 `android/baseline` 라이브러리를 쓰므로 앱 모듈의 중복 파일은 삭제한다.
- 프로젝트 고유 네이티브 기능(Google 로그인, Install Referrer 등)은 앱 모듈에 두고 `MainActivity.configureProjectChannels`에서 **프로젝트 전용 채널**(이름 예: `PROJECT_CHANNEL`)로 등록한다. 공통 채널(SocialChannel 등)의 when 분기에 추가하지 않는다. Dart 쪽 호출 코드는 lib/project 또는 프로젝트 전용 패키지에 둔다.
- 공통 네이티브와 Dart↔네이티브 형식이 다르면(예: 소셜 타입 이름 naver ↔ 코드 N) Dart 프로젝트 코드에서 변환한다. 웹 계약은 그대로.
- 프로젝트 전용 Android 의존성은 `android/app/build.gradle.kts`에 추가한다.
- **iOS**: 프로젝트 전용 Swift는 `ios/Runner/project/`(폴더 동기화 그룹)에 두고 `ProjectHooks`로 초기화·채널·URL 처리를 연결한다. 프로젝트 전용 SPM 패키지(GoogleSignIn 등)는 Xcode 프로젝트에 추가한다. Info.plist의 프로젝트 전용 키(UIBackgroundModes, 권한 설명 문구, LSApplicationQueriesSchemes 추가분)는 유지한다.

## 확인
```bash
flutter pub get && melos run build && flutter analyze        # error 0
flutter build apk --debug && flutter build ios --debug --no-codesign
```
에뮬레이터/실기기에서 splash → 메인 웹 진입, 로그인, 공유, 이미지 선택, 다운로드, 딥링크, 푸시를 확인한다.

## 보고 형식
1. 변경 목록 (파일 이동·삭제·추가)
2. **동작이 달라지는 항목** 표: 항목 / 이관 전 / 이관 후 / 원인(baseline 개선 또는 구조 변경) / 영향
3. 브리지 handler별 동일성 확인 결과 (key별로 응답·부수 동작이 같은지)
4. 사람이 확인해야 할 것 (실기기 QA, 웹 계약 확인 필요 항목)
