# core_network

Flutter 측에서 직접 호출하는 HTTP/API 모듈.

## 사용 범위 (정책)

이 모듈은 **Flutter 네이티브 화면 전용** 네트워크 호출만 담당합니다.

| 영역 | 호출 주체 | 비고 |
|---|---|---|
| Flutter 네이티브 화면 (`feature_map` 등) | **core_network (이 모듈)** | 지도, 지오코딩, 매핑 데이터 등 Flutter UI가 직접 그리는 데이터 |
| WebView 내부 도메인 | WebView (웹) | 사용자 도메인 로직(로그인, 매핑 CRUD 등) 대부분 |
| OS 기능 (다운로드, 권한, 푸시, 소셜) | native (Android/iOS) | `core_channel` 경유 |

## 추가 시 체크리스트

새 datasource/service를 이 모듈에 추가하기 전에 확인.

1. 이 호출은 **Flutter UI(feature_*)가 직접 받는 데이터**인가?  
   → 그렇다면 OK.
2. 같은 호출을 **WebView도 하고 있는가**?  
   → 중복 호출이 됩니다. 둘 중 하나로 일원화하세요.
3. 인증/세션이 필요한 호출인가?  
   → 세션 동기화 방식(쿠키, 토큰 공유)을 명시하세요. 일반적으로 도메인 호출은 WebView에 맡깁니다.

## 의도된 비-목적

- 사용자 도메인 비즈니스 호출(매핑 등록, 사용자 정보 변경 등) — **WebView 담당**.
- 소셜 로그인 호출(Kakao/Naver/Apple) — **native 담당** (`core_channel/social`).
- 파일 업로드/다운로드 — **native 담당** (`core_channel/file`).
