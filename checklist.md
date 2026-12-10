# baseline 최신화 체크리스트 (2026-12-10)

## 계획
Android/iOS 스토어 정책과 Flutter 3.50 기준에 맞춰 baseline의 빌드 환경, 네이티브 설정, 패키지, 소스를 최신화한다.
같은 날 개별 최신화한 dobanjang / donggucollect / maeul-e의 결정을 기준으로 삼고, 프로젝트 고유값은 baseline 기본값(placeholder)으로 둔다.

## 0. 사전 정리
- [x] 미커밋 작업(알려진 버그 수정) 마무리: splash_bloc의 `androidBundleId`/`iOSBundleId` 미정의 에러 해결 후 커밋
- [x] git에 빠져 있던 iOS 프로젝트(xcodeproj, Podfile, Info.plist, Swift 일부), .gitignore 추적 추가
- [x] 작업 전 기준선 확인 (flutter analyze 에러 0)

## 1. Android
- [x] targetSdk 36 유지 확인 (Play 요구 API 36, 2026-08-31)
- [x] AGP 9.3.1 / Gradle 9.5.0 / Kotlin 2.4.21 / Hilt 2.61 / NDK 28.2 / KSP 2.3.15
- [x] 내장 Kotlin 전환 (builtInKotlin=true), KSP 유지
- [x] jvmToolchain(17) → compileOptions Java 17, 빌드 디렉터리 Flutter 템플릿화
- [x] 릴리즈 서명 정보를 key.properties로 분리 (+ key.properties.example)
- [x] Manifest: 미사용/정책 신고 권한 제거, 레거시 권한 maxSdkVersion, requestLegacyExternalStorage 제거
- [x] BaseDialogFragment onBackPressed → OnBackPressedCallback
- [x] 라이브러리(Firebase BoM 34.19.0, Kakao 2.26.0, google-services, crashlytics) 최신화
- [x] backport 잔여 컴파일 에러 수정 (모델 import 경로, v2-navi 의존성)
- [x] debug / release APK 빌드 확인 (targetSdk 36, 16KB 정렬, key.properties 서명)

## 2. iOS
- [x] PrivacyInfo.xcprivacy 추가 (UserDefaults CA92.1)
- [x] UIScene 전환 (SceneManifest, FlutterImplicitEngineDelegate, SceneDelegate URL 처리, restart_app 재등록)
- [x] 채널 init을 controller → binaryMessenger로 변경
- [x] SPM 패키지 버전 고정 및 최신화 (Firebase 12.19.3, Kakao 2.30.0, Naver 5.2.1)
- [x] 배포 타깃 15.6 확인 (이미 통일돼 있음)
- [x] 네이버/카카오 키를 Info.plist에서 읽도록 변경
- [x] backport 잔여 컴파일 에러 수정 (OpenNaviData)
- [x] iOS 빌드 확인 (no-codesign)

## 3. Flutter
- [x] dependency_overrides 최신화 (go_router 18, get_it 9, injectable 3, app_links 7.2, geolocator 14, fluttertoast 10 등)
- [x] flutter_inappwebview 6.2.0-beta.3 + deprecated API 교체
- [x] injectable 3 includeMicroPackages 제거, 패키지 밖 에셋 경로 제거
- [x] material.dart/cupertino.dart → material_ui/cupertino_ui
- [x] build_runner 재생성, flutter analyze 에러 0

## 4. 범용성
- [x] 프로젝트 고유값 위치 정리 (README 표, 스크립트 안내)
- [x] rename_project.sh / setup_new_project_with_upstream.sh 수정 (Kotlin import 미치환 버그)
- [x] README / QUICK_START 갱신
- [x] fresh clone → rename → Android/iOS 빌드 검증

## 5. 검증
- [x] flutter analyze 에러 0 (warning 19건은 기존 미사용 import/필드)
- [x] flutter test (테스트 파일 없음)
- [x] Android APK debug/release 빌드, iOS 빌드

## 6. 후속 작업 (사람 확인 필요)
- [ ] 실기기 실행 및 웹뷰 기능 QA (로그인, 파일 업로드/다운로드, 딥링크, 앱 재시작)
- [ ] iOS 소셜 로그인(카카오/네이버/애플) 콜백 실기기 확인 (SceneDelegate 경로)
- [ ] origin/main 대비 로컬 master 정리 후 push (아래 컨텍스트 노트 참고)
- [ ] docs/ 4개 문서 처리 결정 (실제 코드와 불일치하는 자동 생성 문서)
- [ ] 하위 프로젝트(nudesk, dongdong_e, suwoncare, treemap-flutter, cheonan-ae, depth_api) 최신화

---

# 2차: 하위 프로젝트 동기화 구조 개편 (2026-12-10~)

## 계획
baseline 업데이트를 하위 프로젝트가 `git pull upstream`으로 받되, 프로젝트 고유 기능·키·웹 계약은 유지되도록 baseline을 개편한다.
결정 사항: git upstream merge 방식, 웹 계약은 프로젝트별 설정으로 유지, baseline 먼저 → dobanjang → donggucollect 순서.

## A. 정책 전수 검토
- [x] 정책 조사 완료 (review-findings.md P2)
- [x] Android: targetSdk 36 동작 변경(edge-to-edge 강제, predictive back, 대화면 방향/크기 제한 무시), 권한 정책(사진·동영상, foreground service), 16KB
- [x] Google Play: Zero-Tap Sign-In 복원(2027-04 필수), 메모리·DEX 최적화(2027-02-15), Core Vitals
- [x] iOS/App Store: UIScene(완료), Privacy Manifest(완료), SDK 최소 요건, 계정 삭제, Sign in with Apple, ATS
- [x] 결과를 context-notes에 정리하고 baseline 반영 항목 확정

## B. baseline 소스 전수 점검
- [x] Dart common/core, feature/lib, Kotlin, Swift 영역별 리뷰 → review-findings.md
- [x] Dart↔네이티브↔웹 인터페이스(채널 키, 모델 필드, 브리지 키) 일관성 검증
- [x] 확인된 버그 4건 수정 (SocialType name/code, AnyCodable, NaverUtil toInt, splash.png)
- [x] 실행 확인으로 발견한 P0 3건 수정 (splash 회귀, provider 누락, Remote Config 크래시)
- [x] review-findings.md P1/P2 수정 (남은 항목은 review-findings.md 참고)

## C. 동기화 구조 개편
- [x] 프로젝트 고유 값 분리: Android project.properties, iOS Project.xcconfig, Dart project_values.dart
- [x] Android 공통 코드를 baseline 라이브러리 모듈로 분리 (배포된 앱 패키지는 그대로, 사용자 결정)
- [x] iOS 폴더 동기화 그룹 전환 + ProjectHooks
- [x] 브리지 계층을 프로젝트 소유로 분리 (lib/project/main_web)
- [x] splash를 프로젝트 소유로 분리 (lib/project/splash)
- [ ] baseline 기능은 baseline 모델로 제공, 프로젝트 handler가 웹 형식으로 변환 (adapter)
- [x] 확장 지점: 라우트, DI(initProject), 네이티브 채널(Android override, iOS ProjectHooks)
- [x] main/di/router 표준화 (STRUCTURE_STANDARD.md)
- [x] merge 보호 규칙 (.gitattributes merge=ours) 및 동작 확인
- [x] sync/setup/rename 스크립트 갱신 (fresh clone → rename → 양 플랫폼 빌드 확인)
- [x] 기존 프로젝트 마이그레이션 가이드 (MIGRATION_GUIDE.md)

## D. Zero-Tap Sign-In 복원 기반
- [x] 네이티브: Credential Manager(create/get/clear), 첫 실행 조회 (BackupAgent는 allowBackup=false라 제외)
- [x] 브리지: createRestoreCredential / getRestoreCredential / clearRestoreCredential
- [x] 세션은 웹이 서버에서 받아 설정 (앱의 쿠키 주입 불필요)
- [x] 웹·서버 연동 가이드 RESTORE_CREDENTIALS.md (프로젝트별 웹·서버 작업 필요)

## E. 하위 프로젝트 적용
- [ ] dobanjang (다른 세션 작업 여부 확인 후)
- [ ] donggucollect (Groovy → KTS 포함)
