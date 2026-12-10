# baseline 구조 표준 (2026-12-10 적용)

목표: 하위 프로젝트가 `git pull upstream`으로 baseline 업데이트를 받되, 프로젝트 고유 기능·키·웹 계약·서비스 흐름은 그대로 유지한다.

## 1. 소유 경계

| 영역 | 소유 | baseline 업데이트 시 |
|---|---|---|
| `lib/main.dart`, `lib/injection/di.dart`, `lib/util/router_util.dart` | baseline 표준 | 그대로 반영 |
| `package/common/*`, `package/core/*`, `package/feature/*` (baseline 패키지) | baseline | 그대로 반영 |
| Android/iOS 네이티브 공통 코드 (채널, 유틸, 모델) | baseline | 그대로 반영 |
| `lib/project/**` (설정, 라우트, DI, splash, 메인 웹 화면·브리지 key·handler) | 프로젝트 | 템플릿 (아래 merge 규칙) |
| 프로젝트 전용 패키지 (`package/feature/feature_map` 등) | 프로젝트 | 해당 없음 |
| 고유 값 (applicationId, 키, 서버 URL, 앱 이름, 아이콘, Firebase 설정) | 프로젝트 전용 설정 파일 | 해당 없음 |


### 현재 lib 구조
```
lib/
├── main.dart                 # baseline
├── app/app_contract.dart     # baseline: ProjectApp, ProjectRoutes 계약
├── injection/di.dart         # baseline
├── util/router_util.dart     # baseline
└── project/                  # 프로젝트 소유
    ├── project_app.dart      # fixTextScale, globalProviders
    ├── project_routes.dart   # splashBuilder, mainWebBuilder, mainWebProviders, routes
    ├── injection/project_di.dart  # 프로젝트 패키지 모듈 (initProject)
    ├── splash/               # splash 흐름
    └── main_web/             # 메인 웹 화면, ReceiveBridgeKey, SendBridgeKey, 브리지 handler
```

### merge 규칙 (.gitattributes)
- `lib/project/** merge=ours`: baseline merge 시 양쪽이 모두 수정한 파일은 프로젝트 쪽 유지, baseline만 수정한 파일(프로젝트가 손대지 않은 템플릿)은 반영.
- 드라이버 등록이 필요하다: `git config merge.ours.driver true` (sync_from_baseline.sh, setup_new_project_with_upstream.sh가 자동 실행).
- 임시 저장소로 동작 확인함 (양쪽 수정 → 프로젝트 유지, baseline만 수정 → 반영).
- 주의: 프로젝트가 수정한 템플릿 파일에는 baseline의 템플릿 개선이 자동으로 들어가지 않는다. 필요하면 baseline 커밋을 참고해 수동 반영한다.

## 2. main 표준

baseline이 소유하고, 프로젝트별 차이는 `lib/project/project_app.dart`의 값으로만 표현한다.

```dart
// lib/main.dart (baseline 소유)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();               // baseline + 프로젝트 모듈 등록 완료까지 대기
  Bloc.observer = CustomBlocObserver();
  AppLinkUtil.initialLink = await AppLinkUtil.safeInitialLink(); // 실패 시 null (try/catch)
  runApp(
    MultiBlocProvider(
      providers: [
        // baseline 공통 전역 provider (lazySingleton은 .value)
        BlocProvider.value(value: GetIt.I<AppLinkBloc>()),
        BlocProvider.value(value: GetIt.I<PreferencesCubit>()),
        BlocProvider.value(value: GetIt.I<PermissionCubit>()),
        BlocProvider(create: (_) => GetIt.I<FirebaseCubit>()),
        ...projectApp.globalProviders,          // 프로젝트 추가 전역 provider
      ],
      child: MaterialApp.router(
        routerConfig: RouterUtil.router,
        builder: projectApp.fixTextScale ? fixedTextScaleBuilder : null,
      ),
    ),
  );
}
```

```dart
// lib/project/project_app.dart (프로젝트 소유)
final projectApp = ProjectApp(
  fixTextScale: true,          // maeul-e, nudesk: 시스템 글자 크기 무시 (현재 동작 유지)
  globalProviders: [],
);
```

현재 프로젝트 동작과의 대응:
- FirebaseCubit 전역 제공: maeul-e, dobanjang, nudesk, dongdong_e가 이미 사용 → 표준에 포함 (나머지 프로젝트는 추가만 되고 흐름 변화 없음)
- 초기 딥링크 try/catch: maeul-e, dobanjang 방식 → 표준에 포함 (실패 시 null, 기존과 동일하게 링크 없이 시작)
- `await configureDependencies()` / `await _init()`: donggucollect, nudesk, dongdong_e는 await 없음 → 표준에서 await (등록 완료 전 접근 race만 제거, 흐름 동일)
- 글자 크기 고정: maeul-e, nudesk만 → 프로젝트 옵션

## 3. DI 표준

baseline 패키지 모듈은 baseline `di.dart`가, 프로젝트 패키지 모듈은 프로젝트 파일이 별도 initializer로 등록한다.

```dart
// lib/injection/di.dart (baseline 소유)
@InjectableInit(externalPackageModulesBefore: [/* baseline 패키지 모듈 */])
Future<void> configureDependencies() async {
  await getIt.init();
  await configureProjectDependencies(getIt);   // lib/project/project_di.dart
}
```

```dart
// lib/project/project_di.dart (프로젝트 소유)
@InjectableInit(
  initializerName: 'initProject',
  externalPackageModulesBefore: [
    ExternalModule(FeatureMapPackageModule),       // 예: maeul-e, dongdong_e
    ExternalModule(FeatureQrScannerPackageModule), // 예: donggucollect, dongdong_e
  ],
)
Future<void> configureProjectDependencies(GetIt getIt) async => getIt.initProject();
```

- 구현 시 검증: 같은 앱 패키지에 `@InjectableInit`이 두 개면 lib/의 `@injectable` 클래스가 양쪽에 중복 등록될 수 있으므로 `generateForDir`로 스캔 범위를 나눈다 (예: 프로젝트 initializer는 외부 모듈만 등록).
- injectable 3에서 제거된 `includeMicroPackages`는 표준에서 삭제 (현재 maeul-e, donggucollect, nudesk, dongdong_e에 남아 있음, 동작 영향 없음)
- feature_image_viewer는 baseline 모듈로 항상 등록 (dobanjang, donggucollect는 등록만 추가되고 사용 경로는 그대로)

## 4. router 표준

baseline이 골격(splash → shell(main web + 서버 선택 뷰) → baseline 화면)을 소유하고, 프로젝트가 splash 화면, 메인 웹 화면 추가 provider, 고유 라우트를 기여한다.

```dart
// lib/util/router_util.dart (baseline 소유) — 구조
GoRouter(
  routes: [
    GoRoute(path: splash, builder: projectRoutes.splashBuilder),   // 프로젝트 splash
    ShellRoute(
      builder: /* 서버 선택 뷰 등 baseline 공통 */,
      routes: [
        GoRoute(path: mainWeb, pageBuilder: /* baseline 공통 provider + projectRoutes.mainWebProviders */),
        GoRoute(path: imageViewer, ...),                            // baseline 화면
        ...projectRoutes.routes,                                    // 프로젝트 화면 (mapping, qrScanner, phoneSign 등)
      ],
    ),
  ],
)
```

```dart
// lib/project/project_routes.dart (프로젝트 소유)
final projectRoutes = ProjectRoutes(
  splashBuilder: (_, __) => /* 프로젝트 splash + provider */,
  mainWebProviders: [ /* OpenNaviCubit, MainWebSectionCubit 등 프로젝트 브리지가 쓰는 것 */ ],
  routes: [ /* GoRoute(path: ProjectRoutePath.mapping, ...) */ ],
);
```

- 라우트 경로: baseline 경로는 `RouterData`(baseline), 프로젝트 경로는 `lib/project`의 상수로 분리 (현재는 프로젝트가 공유 enum `RouterData`에 직접 추가해 충돌)
- 메인 웹 화면 공통 provider: lazySingleton은 `.value`, factory는 `create` (baseline 등록 방식 기준으로 통일)

## 5. 프로젝트 고유 값 파일

| 파일 | 내용 |
|---|---|
| `android/project.properties` | applicationId, versionCode/Name, 앱 이름, APK 이름, scheme, 카카오/네이버 키 (build.gradle.kts가 resValue로 적용) |
| `ios/Flutter/Project.xcconfig` | 번들 ID, 개발 팀, 표시/번들 이름, URL scheme, 카카오/네이버 키, Google/추가 scheme (Info.plist가 $(변수)로 참조), ATS_EXCEPTION_DOMAINS(http 허용 도메인, 빌드 단계에서 Info.plist에 추가) |
| `android/app/src/main/res/xml/network_security_config.xml` | http 허용 도메인, 인증서 고정 등 네트워크 보안 설정 |
| `ios/Runner/Runner.entitlements` | 푸시, Apple 로그인, associated-domains |
| `package/common/common_resource/lib/project/project_values.dart` | 스토어 ID, 서버 목록 기본값, contextPath, 이미지 다운로드 경로, 외부 서비스 키 |
| `android/key.properties` | release 서명 (git 제외) |
| `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` | Firebase 설정 (프로젝트가 교체, baseline은 변경하지 않음) |

## 6. 네이티브 구조

### Android
- `android/baseline` 라이브러리 모듈 (namespace `com.brownik.baseline.core`, baseline 소유): 채널, 유틸, 모델, 공통 리소스, 공통 SDK 의존성(api).
- 앱 모듈 (namespace = 프로젝트의 배포된 패키지, 프로젝트 소유): `MainApplication`, `MainActivity : BaselineActivity`, `FCMService : BaselineMessagingService`만 둔다. 배포된 패키지명과 manifest 컴포넌트 이름은 바꾸지 않는다.
- 프로젝트 확장: `MainActivity`에서 `initProject(savedInstanceState)`, `configureProjectChannels(flutterEngine)` override. 프로젝트 전용 의존성은 앱 모듈 build.gradle.kts에 추가.
- 공통 코드가 쓰는 프로젝트 값 리소스(client_id 등)는 라이브러리 기본값을 앱 resValue가 덮어쓴다.

### iOS
- 공통 Swift 코드(`ios/Runner/channel`, `model`, `util`)는 폴더 동기화 그룹이라 파일 추가·삭제가 pbxproj를 바꾸지 않는다.
- 프로젝트 확장: `ios/Runner/project/ProjectHooks.swift` (프로젝트 소유) — `didFinishLaunching`, `registerChannels(messenger:)`, `handleOpenURL`. 프로젝트 전용 Swift 파일도 `ios/Runner/project/`에 둔다.

## 7. merge 규칙 대상 (.gitattributes, merge=ours)
`lib/project/**`, `package/common/common_resource/lib/project/**`, `android/project.properties`, `ios/Flutter/Project.xcconfig`, `ios/Runner/project/**`, `ios/Runner/Runner.entitlements`, `android/app/src/main/res/xml/network_security_config.xml`

## 8. baseline 변경 시 지킬 것
- 프로젝트 소유 파일(값 파일, lib/project 템플릿)은 merge=ours라 baseline의 템플릿 변경이 이미 수정된 프로젝트에 전달되지 않는다. baseline 코드는 새 key·새 설정이 **없어도 기본값으로 동작**해야 한다 (예: `notificationChannelId`, `ATS_EXCEPTION_DOMAINS`).
- 프로젝트가 직접 추가해야 하는 새 항목은 커밋 메시지와 이 문서에 적는다.
- 웹 브리지 형식, 브리지 key, 응답 형태는 baseline에서 바꾸지 않는다 (MIGRATION_GUIDE 원칙 1).

## 9. 남은 일
- 기존 프로젝트를 이 구조로 옮기는 마이그레이션 가이드 (dobanjang, donggucollect 적용하며 작성)
- 프로젝트별로 Info.plist 권한 문구·ATS 도메인, AndroidManifest 추가 항목은 아직 공통 파일에 있어 merge 시 충돌할 수 있다 (적용하며 분리 여부 판단)
