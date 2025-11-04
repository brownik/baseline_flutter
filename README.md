# Flutter Baseline Project

이 프로젝트는 여러 Flutter 앱의 기반(Baseline)으로 사용되는 템플릿입니다.

## 🚀 빠른 시작

### 새 프로젝트 만들기

```bash
# 1. GitLab에 새 빈 프로젝트 생성

# 2. 스크립트 실행
./setup_new_project_with_upstream.sh \
  my_project_name \
  com.company.myproject \
  https://gitlab.com/your-org/my-project.git

# 3. 새 프로젝트로 이동하여 의존성 설치
cd ../my_project_name
flutter clean && flutter pub get
cd ios && pod install && cd ..
melos run pub_get_build

# 4. 실행
flutter run
```

### Baseline 업데이트 받기

```bash
# 프로젝트 디렉토리에서
./sync_from_baseline.sh
```

## 📚 문서

- **[QUICK_START.md](./QUICK_START.md)** - 5분 빠른 시작 가이드
- **[BASELINE_USAGE_GUIDE.md](./BASELINE_USAGE_GUIDE.md)** - 상세 사용 가이드

## 🛠️ 도구

### 스크립트

| 파일 | 설명 |
|------|------|
| `setup_new_project_with_upstream.sh` | 새 프로젝트 자동 생성 |
| `sync_from_baseline.sh` | Baseline 업데이트 동기화 |
| `rename_project.sh` | 프로젝트명 수동 변경 |

### 편의 명령어 (선택사항)

```bash
# ~/.zshrc 또는 ~/.bashrc에 추가
source /path/to/baseline/.baseline_aliases

# 사용 가능한 명령어
bl-new <name> <package> <url>  # 새 프로젝트
bl-sync                         # 업데이트 동기화
bl-check                        # Baseline 상태 확인
bl-diff                         # 차이점 확인
```

## 🏗️ 프로젝트 구조

```
baseline/
├── package/                    # Melos 패키지
│   ├── common/                # 공통 컴포넌트
│   │   ├── common_base/
│   │   ├── common_model/
│   │   ├── common_resource/
│   │   ├── common_ui/
│   │   └── common_util/
│   ├── core/                  # 핵심 기능
│   │   ├── core_channel/
│   │   ├── core_data/
│   │   ├── core_database/
│   │   └── core_network/
│   └── feature/               # 기능 모듈
│       ├── feature_server/
│       └── feature_web/
├── lib/                       # 메인 앱
├── android/                   # Android 설정
└── ios/                       # iOS 설정
```

## 📋 Baseline 수정 규칙

### ✅ Baseline에서 관리 (모든 프로젝트에 영향)

- `package/` 디렉토리의 모든 공통 패키지
- 공통 유틸리티 및 설정
- 공통 UI 컴포넌트

### ❌ 프로젝트별로 관리 (Baseline 수정 금지)

- Firebase 설정 파일
- 앱 이름, 아이콘
- 프로젝트별 feature 코드

## 🔄 업데이트 워크플로우

### Baseline 개발자

```bash
# Baseline 저장소에서 공통 기능 개발
git add .
git commit -m "feat: Add new common feature"
git push origin main

# 각 프로젝트에서 업데이트 받도록 안내
```

### 프로젝트 개발자

```bash
# 주기적으로 Baseline 업데이트 체크
git fetch upstream
git log upstream/main --oneline --since="1 week ago"

# 필요한 업데이트가 있으면 적용
./sync_from_baseline.sh

# 테스트 후 푸시
flutter test
git push origin main
```

## 🎯 사용 사례

### 예시 1: 여러 프로젝트 관리

```bash
baseline/                      # Baseline (원본)
├── setup_new_project_with_upstream.sh
└── sync_from_baseline.sh

shopping_app/                  # 프로젝트 A
├── origin → shopping-app.git
├── upstream → baseline.git
└── sync_from_baseline.sh

delivery_app/                  # 프로젝트 B
├── origin → delivery-app.git
├── upstream → baseline.git
└── sync_from_baseline.sh

social_app/                    # 프로젝트 C
├── origin → social-app.git
├── upstream → baseline.git
└── sync_from_baseline.sh
```

### 예시 2: 보안 패치 배포

```bash
# Baseline에서 보안 패치 커밋
cd baseline/
git commit -m "security: Fix authentication vulnerability"
git push origin main

# 모든 프로젝트에 자동 적용
cd ../shopping_app && ./sync_from_baseline.sh
cd ../delivery_app && ./sync_from_baseline.sh
cd ../social_app && ./sync_from_baseline.sh
```

## ⚙️ 기술 스택

- **Flutter**: ^3.9.2
- **State Management**: flutter_bloc
- **DI**: get_it, injectable
- **Routing**: go_router
- **Build System**: melos (모노레포)
- **Network**: dio, retrofit
- **Database**: drift (SQLite)

## 📦 주요 패키지

### Common
- `common_base`: 기본 구조 및 추상화
- `common_model`: 공통 데이터 모델
- `common_resource`: 리소스 (이미지, 폰트 등)
- `common_ui`: 공통 UI 컴포넌트
- `common_util`: 유틸리티 함수

### Core
- `core_channel`: 네이티브 채널 통신
- `core_data`: 데이터 레이어 (Repository)
- `core_database`: 로컬 데이터베이스
- `core_network`: 네트워크 통신

### Feature
- `feature_server`: 서버 관련 기능
- `feature_web`: 웹뷰 관련 기능

## 🔧 개발 명령어

```bash
# 의존성 설치
flutter pub get
melos run pub_get_build

# 코드 생성
melos run build

# 의존성 + 코드 생성
melos run pub_get_build

# 클린 빌드
flutter clean
flutter pub get
cd ios && pod install && cd ..
melos run pub_get_build
```

## 🐛 문제 해결

### 빌드 오류

```bash
# 완전 클린 빌드
flutter clean
rm -rf ios/Pods ios/Podfile.lock
rm pubspec.lock
flutter pub get
cd ios && pod install && cd ..
melos run pub_get_build
```

### Upstream 설정 오류

```bash
# Upstream 확인
git remote -v

# Upstream 추가 (없는 경우)
git remote add upstream <baseline-url>
```

### 충돌 해결

```bash
# 충돌 파일 확인
git status

# 내 변경사항 우선
git checkout --ours <file>

# Baseline 변경사항 우선  
git checkout --theirs <file>

# 해결 후
git add .
git commit
```

## 📞 지원

문제가 발생하면:
1. [BASELINE_USAGE_GUIDE.md](./BASELINE_USAGE_GUIDE.md) 참고
2. 팀 리드에게 문의
3. GitLab Issue 등록

## 📄 라이선스

사내 프로젝트 - 비공개

---

**최종 수정**: 2025-11-04

