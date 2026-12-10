# Google Play Zero-Tap Sign-In 복원 연동 가이드 (웹·서버 담당자용)

## 왜 필요한가
- Google Play 기술 품질 요구사항: **2027년 4월부터** 로그인 기능이 있는 모든 모바일·태블릿 앱은 새 기기로 옮겼을 때 로그인 상태를 자동 복원해야 한다.
- 개발 프레임워크·인증 방식과 무관하다. 카카오·네이버·Apple 같은 연합 로그인만으로는 충족되지 않는다.
- 미준수 시 Play 노출·게시에 영향이 있을 수 있다. 금융·의료 등 규제 앱은 시행 전 Play Console에서 면제 신청 가능, 세부 예외 기준은 Google이 추후 공지.
- iOS에는 해당 요구사항이 없다 (앱은 `reason: "unsupported"`로 응답).

## 구조
앱(WebView)은 Android Credential Manager의 **복원 키(Restore Credential)** 생성·조회·삭제만 하고, 서버와의 통신과 세션 발급은 **웹과 서버**가 한다.

```
[로그인 직후]  웹 → 서버: 생성 옵션 요청 → 웹 → 앱 createRestoreCredential(requestJson)
               앱 → 웹: responseJson → 웹 → 서버: 등록(공개키 저장)
[새 기기 첫 실행, 로그인 안 된 상태]
               웹 → 서버: 조회 옵션 요청(비인증) → 웹 → 앱 getRestoreCredential(requestJson)
               앱 → 웹: responseJson → 웹 → 서버: 서명 검증 → 새 세션(쿠키) 발급 → 웹 새로고침
[로그아웃/세션 무효화]
               웹 → 앱 clearRestoreCredential → 서버: 해당 credId 비활성화
```

## 브리지 계약 (baseline 템플릿 기본값, 프로젝트에서 key 이름 변경 가능)
호출: `window.flutter_inappwebview.callHandler('WebViewChannel', JSON.stringify({key, data}))`

| key | 요청 data | 응답 |
|---|---|---|
| `createRestoreCredential` | `{requestJson: "<서버가 만든 creation options JSON 문자열>"}` | `{responseJson?, reason?, message?}` |
| `getRestoreCredential` | `{requestJson: "<서버가 만든 authentication options JSON 문자열>"}` | `{responseJson?, reason?, message?}` |
| `clearRestoreCredential` | `{}` | `{reason?, message?}` |

`reason`이 없으면 성공. 값은 다음 중 하나.
- `unsupported`: iOS, Android 9 미만, Google Play 서비스 미지원 기기 → 일반 로그인 화면으로 진행
- `no_credential`: 복원 키 없음 (새 기기가 아니거나 이전 기기에서 만든 적 없음) → 일반 로그인
- `canceled`, `error`, `channel_error`: 실패. 재시도 루프를 만들지 말고 일반 로그인으로 진행

## 서버 요구사항 (공식 구현 가이드 요약)
- WebAuthn relying party 서버 (패스키 서버와 같은 구조). Digital Asset Links(assetlinks.json)는 필요 없음.
- **생성 옵션**: `challenge`, `user.id`는 패딩 없는 Base64URL, `user.id`는 1~64바이트. `rp.id`는 서비스 도메인. `pubKeyCredParams`에 ES256(-7) 포함(RS256(-257) 선택). `authenticatorSelection: {residentKey: "required", userVerification: "required"}`.
- **조회 옵션**: 비인증 엔드포인트. `allowCredentials: []`, `userVerification: "preferred"` 또는 `"discouraged"` (Android가 required를 discouraged로 바꿈 → 서버는 `uv=false` 허용).
- 생성 응답을 검증하고 공개키와 credId를 저장한다. 패스키와 구분되도록 타입을 표시한다. 사용자 1명이 기기 여러 대면 키도 여러 개(1:N).
- 조회 응답의 `userHandle`로 사용자를 찾고 저장된 공개키로 서명(SHA256withECDSA)을 검증한 뒤 **새 세션**을 발급한다. 이전 기기의 쿠키를 복사하는 방식은 쓰지 않는다.
- 로그아웃·비밀번호 변경·401 시 해당 credId를 비활성화한다. 오래된 키 정리 정책을 둔다.
- MFA는 처리하지 않는다 (기기 간 전송 자체가 소유 증명이므로 추가 MFA를 요구하지 않는 것을 권장).

## 웹 구현 체크리스트
- [ ] 로그인 성공 직후(소셜 로그인 포함) 한 번 `createRestoreCredential` 호출 후 서버에 등록
- [ ] 이미 로그인된 사용자가 키가 없으면(서버 기준) 다음 실행 때 생성
- [ ] 첫 화면에서 로그인 세션이 없으면 `getRestoreCredential` 시도 → 성공 시 서버 검증 후 세션 쿠키 설정·새로고침, 실패면 일반 로그인 화면
- [ ] 로그아웃 시 `clearRestoreCredential` + 서버 credId 비활성화
- [ ] iOS/미지원 기기(`unsupported`)에서 기존 흐름이 그대로 동작하는지 확인

## 테스트
- Android 9 이상 + Google Play 서비스 24.22 이상 기기/에뮬레이터
- 기기 간 전송: 새 기기 설정 시 이전 기기에서 데이터 복사. 클라우드 백업은 Google 계정 백업이 켜져 있어야 함
- 앱 삭제 시 로컬 키도 삭제됨, 클라우드 사본은 백업 비활성 57일 후 삭제
- baseline 에뮬레이터 확인: 샘플 옵션으로 생성 → 조회(같은 credential id) → 삭제 → 조회 시 `no_credential`

## 앱 쪽 범위와 제한
- 앱 첫 실행 시 웹이 조회하는 방식(Tier 2)만 지원한다. 기기 설정 중 복원(BackupAgent.onRestoreFinished, Tier 1)은 앱이 서버를 직접 호출해야 하고 현재 `allowBackup=false`라 지원하지 않는다.
- 공식 문서: https://support.google.com/googleplay/android-developer/answer/17492799 , https://developer.android.com/identity/sign-in/restore-credentials-implementation
