# baseline 소스 전수 점검 결과 (2026-12-10)

영역별 리뷰(Dart common/core, Dart feature/lib, Kotlin, Swift)와 정책 조사 결과를 합친 작업 목록.
[x]는 수정 완료, [실행확인]은 에뮬레이터/시뮬레이터에서 실제로 재현·확인한 항목.

## P0. 앱 사용 불가 / 크래시 (완료)
- [x] [실행확인] splash 첫 이벤트 미전송 → 앱이 splash에서 멈춤 (2a8dbfa 회귀)
- [x] [실행확인] MainWebScreen의 FirebaseCubit/OpenExternalLinkCubit provider 누락 → 메인 진입 크래시
- [x] SubWebDialog의 provider 없는 BlocListener → window.open 시 크래시
- [x] [실행확인] Android Remote Config decode 예외 → 앱 종료
- [x] 소셜 로그인/로그아웃 type.name vs code 불일치 → 항상 실패
- [x] iOS AnyCodable.toJsonObject 중첩 함수 → iOS SNS 공유 항상 실패
- [x] Android NaverUtil errorCode.toInt() 크래시, iOS Naver 에러 매핑
- [x] splash.png 누락 시 에러 위젯

## P1. 기능 버그 (사용자 기능이 동작하지 않음)
### Dart
- [x] ShareUseCase가 {socialType, data} 대신 data만 전송 → shareSns가 Android/iOS 모두 디코드 실패 (share_use_case.dart, share_cubit.dart)
- [x] PickerType.getType('camera') StateError (image_util.dart: 생성자 인자 버려짐, name이 Enum.name 가림)
- [x] url_launcher_util openUrl 실패 콜백 미호출(`failOpenUrl;`), goStore await 누락
- [x] FirebaseCubit data null TypeError 처리 / [보류] 에러 상태 emit (dobanjang·dongdong_e에 에러 다이얼로그가 새로 뜨게 됨)
- [ ] splash_bloc 서버 목록 병합: `value as Map<String,String>` 항상 실패 + 빈 catch + 전역 맵 직접 변경 → devServer 목록 미표시
- [ ] base_web_screen 메인 URL 비교(WebUri vs String) 항상 true → 백키 종료 안내 미동작
- [ ] shouldOverrideUrlLoading이 tel:/sms:/intent:/market: 미처리 → ERR_UNKNOWN_URL_SCHEME
- [ ] getFcmToken 브리지 timeout 없음 (signIn도 같이 멈춤)
- [x] ServerView `_resetInFlight` 영구 true (권한 거부/실패 시 복구 없음)
- [x] SubWebDialog async 후 context 사용, jsonDecode 미처리, onCloseWindow 없음
- [ ] 브리지 switch 전체 예외 처리 없음 (key/data 누락 시 TypeError, 웹 promise 미응답)
- [x] GetRemoteConfigUseCase가 repository.getToken 호출
- [x] trySignOut void async, request_permission/sign_in fromJson null 구멍
- [x] 스토어 버전 비교 3자리 가정 (RangeError → 강제 업데이트 무력화)
- [ ] DownloadRequestData.fileUrl nullable vs native non-null
- [ ] DraggableSheetMixin 리스너 누수, base_screen dispose async / screenGo mounted
### Android
- [ ] FCM 알림 탭 데이터가 Dart로 전달되지 않음 (putParcelable vs getString, 콜드스타트 미처리, Dart 핸들러 없음)
- [ ] FCM PendingIntent requestCode 0 고정 → 첫 알림 extras 재사용
- [x] NetworkUtil.unRegister 응답 없음 → Dart 15s timeout
- [x] NetworkUtil 싱글턴 콜백 재등록 예외 (엔진 재생성 시)
- [~] 권한 (빈 grantResults, Android 12+ FINE 단독 요청은 수정함 / 재요청 차단 로직·동시 요청은 보류): 동시 요청 시 pendingPermissionReply 덮어씀 / 다이얼로그 취소(빈 grantResults)를 granted로 처리 / Android 12+ FINE 단독 요청 무시 / 재요청 차단 로직이 목록 전체 기준 / 권한 기록 키가 Dart preferences와 같은 공간
- [-] getPreferences 타입: 웹이 문자열만 저장하므로 플랫폼 간 동일 (사용자 확인, 수정 안 함)
- [ ] 소셜 Util 전역 listener 공유 → 응답 엇갈림, Activity 누수
- [ ] Naver accessToken null → "null" 문자열
- [x] kakaomap resolveActivity가 queries 누락으로 항상 null → 항상 스토어 이동
- [x] KakaoShareTemplate 하드코딩 `sum="Total"`, `sumOp="15000원"` (모든 feed 공유에 노출)
- [ ] DownloadUtil: Android 9 WRITE 권한 미요청, Q+ legacy fallback 무의미, 알림 requestCode 0, endOfStream 없음
- [x] BaseStreamHandler 직렬화 예외 미처리 → 크래시
- [ ] signOut에 "A"(Apple) 분기 없음 (iOS와 불일치)
### iOS
- [x] Apple 로그인 identityToken이 "Optional(1234 bytes)" 문자열로 전달 → 서버 검증 실패
- [x] Apple 로그인 비-AppleID credential 응답 누락, presentationAnchor 강제 언래핑
- [x] SmsUtil delegate가 항상 nil → 작성 화면 안 닫힘, 응답 없음
- [x] AnyCodable/EncodableExtension: NSNumber 0/1이 Bool로 변환
- [ ] 권한 동시 요청 슬롯 덮어씀, 재요청 차단 로직(Android와 동일 문제)
- [x] KakaoShareTemplate likeCount/commentCount 뒤바뀜
- [x] DownloadUtil HTTP 상태 미검사(404 페이지를 파일로 저장), fileName 경로 정제
- [x] NetworkUtil ifa_addr nil 크래시 가능
- [ ] Kakao 톡 로그인 취소 시 계정 로그인 재진입, 강제 언래핑 다수
- [ ] 알림 탭 시 foregroundInactive scene에서 파일 열기 실패

## P2. 정책 / 설정
- [x] (iOS) Runner.entitlements 없음 → APNs(aps-environment), Sign in with Apple, associated-domains 미동작
- [ ] (iOS) ATS: NSAllowsArbitraryLoadsInWebContent와 함께라 NSAllowsArbitraryLoads 무시, NSExceptionDomains 빈 키
- [ ] (iOS) FlutterDeepLinkingEnabled=true + app_links 이중 처리 → false (maeul-e 선례)
- [ ] (iOS) Info.plist: Kakao URL scheme `kakao{앱키}` 형식 아님, 빈 scheme, kakaonavi-sdk 쿼리 누락, 미사용 Bluetooth 설명, Documents 파일 앱 노출
- [ ] (공통) Remote Config minimumFetchInterval=0 운영 적용
- [ ] (Android) 알림 채널: default_notification_channel_id meta-data가 activity 안에 있어 무시, 채널 ID/이름 하드코딩, small icon 컬러
- [ ] (Android) application의 showWhenLocked/turnScreenOn, 전역 usesCleartextTraffic, 미사용 권한(RECEIVE_BOOT_COMPLETED, ACCESS_NOTIFICATION_POLICY, ACCESS_MEDIA_LOCATION), AD_ID(Firebase Analytics) Data safety 반영
- [x] (Android) configChanges에 locale|layoutDirection|fontScale|density 누락
- [ ] (Android 16) edge-to-edge: 상태바 아이콘이 밝은 배경에서 흰색 [실행확인], statusBarColor 무시됨
- [ ] (Android 16/17) 대화면 방향 고정 무시 → 회전·리사이즈 대응 (2027-04 대화면 품질 Tier 3, 2027-08 API 37 opt-out 폐지)
- [ ] (WebView) release에서 isInspectable, allowUniversalAccessFromFileURLs, MIXED_CONTENT_ALWAYS_ALLOW
- [ ] (보안) 앱 링크 ?url= host 검증 없음 + 브리지 origin 검사 없음
- [ ] (Play 2027-04) Zero-Tap Sign-In 복원 → checklist D 단계
- [ ] (Play 2027-02-15) 메모리·DEX 기준 모니터링
- [ ] (Apple 2027-04) Xcode 27 / iOS 27 SDK

## P3. 구조 (checklist C 단계에서 처리)
- 브리지 key/라우트/DI/네이티브 채널 확장 지점, 프로젝트 고유 값 분리, Kotlin 패키지 고정
- 브리지 응답 형식: 운영 중인 웹이 현재 형식에 의존하므로 유지 (변경 금지)
- ResultState/에러 타입 통일, 채널 key 상수화, ModelUtil 등록 의존 제거
- 죽은 코드: core_database(빈 패키지), CommonService/CommonRemoteDataSource 빈 클래스, NiceOauth 미구현, SubWebCubit, 미사용 Kotlin base 클래스와 의존성(retrofit, moshi, lottie, security-crypto)
- 하드코딩: image_viewer 파일명 '마을e척척_', NICE 경로, 'baseServer'/'latestServer' 문자열, 알림 문구
- common_ui 위젯이 BaseView 상속 (SafeArea 이중 적용), Dio 설정 5회 중복

## 보류 (현재 하위 프로젝트 동작이 바뀌므로 사용자 확인 필요)
- 메인 URL 뒤로가기 비교(WebUri vs String): 지금은 항상 goBack. 고치면 메인 화면에서 히스토리가 있어도 종료 안내가 뜸
- FlutterDeepLinkingEnabled: maeul-e·dobanjang false, donggucollect·nudesk·dongdong_e true. baseline 값을 바꾸면 해당 프로젝트 딥링크 동작이 달라짐
- Android 15+ edge-to-edge: 상태바가 투명해져 밝은 화면에서 흰색 아이콘이 안 보임 (실행 확인). 상태바 아이콘 색/영역 처리 결정 필요
- 대화면(sw≥600dp) 방향 고정 무시: 2027-04 대화면 품질 기준, 2027-08 API 37에서 opt-out 폐지. 가로/리사이즈 대응 범위 결정 필요
- 권한 재요청 차단 로직: 이전에 요청한 적 있으면 시스템 다이얼로그 없이 거부 처리. 고치면 다이얼로그가 다시 뜸
- FirebaseErrorState emit, 카카오톡 로그인 취소 시 계정 로그인 재진입, FCM 알림 탭 데이터 전달(현재 Dart 수신부 없음), SubWebDialog window.close 처리
- Android 9 다운로드(WRITE 권한 미요청), usesCleartextTraffic 전역 허용(사내 http 서버 사용 여부 확인 필요)
