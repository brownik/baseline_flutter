# Baseline 프로젝트 관리 가이드

Baseline을 기반으로 새 프로젝트를 만들고 업데이트를 지속적으로 받는 방법을 설명합니다.

## 📑 목차

1. [방법 1: Fork + Upstream 관리 (권장)](#방법-1-fork--upstream-관리-권장)
2. [방법 2: 공유 패키지 분리 (고급)](#방법-2-공유-패키지-분리-고급)
3. [비교표](#비교표)

---

## 방법 1: Fork + Upstream 관리 (권장)

### 🎯 특징
- ✅ 설정이 간단하고 즉시 사용 가능
- ✅ Baseline 업데이트를 선택적으로 받을 수 있음
- ✅ 각 프로젝트가 독립적으로 커스터마이징 가능
- ⚠️ 업데이트 시 충돌 가능성 있음 (해결 필요)

### 📋 사용 방법

#### 1단계: 새 프로젝트 생성

```bash
# GitLab에 새 프로젝트 생성 후

cd /path/to/baseline
./setup_new_project_with_upstream.sh shopping_app com.mycompany.shopping https://gitlab.com/your-org/shopping-app.git
```

**스크립트가 자동으로 처리하는 것들:**
- ✅ 프로젝트 복사
- ✅ Git remote 설정 (origin: 새 프로젝트, upstream: baseline)
- ✅ 프로젝트명/패키지명 변경
- ✅ 첫 커밋 및 푸시

#### 2단계: 수동 설정

```bash
cd ../shopping_app

# Firebase 설정 교체
# - android/app/google-services.json
# - ios/Runner/GoogleService-Info.plist

# 의존성 재설치
flutter clean
flutter pub get
cd ios && pod install && cd ..
melos run pub_get_build

# 테스트
flutter run
```

#### 3단계: Baseline 업데이트 받기

```bash
# 프로젝트 디렉토리에서
./sync_from_baseline.sh
```

**동기화 옵션:**
1. **자동 병합 (Merge)**: 모든 변경사항 가져오기
2. **리베이스 (Rebase)**: 깔끔한 히스토리 유지
3. **체리픽 (Cherry-pick)**: 특정 커밋만 선택

### 💡 실무 팁

#### 충돌 최소화 전략

```bash
# 1. 프로젝트별 파일은 별도 디렉토리에 관리
lib/
  ├── core/          # baseline에서 관리 (수정 자제)
  ├── shared/        # baseline에서 관리 (수정 자제)
  └── features/      # 프로젝트별 코드 (자유롭게 수정)
      └── shopping/  # 이 프로젝트만의 기능

# 2. 공통 설정 파일 분리
# baseline에서 제공하는 설정
lib/config/base_config.dart

# 프로젝트별 설정 (이 파일만 수정)
lib/config/app_config.dart
```

#### 정기 업데이트 워크플로우

```bash
# 1. 매주 또는 매월 정기적으로 체크
git fetch upstream
git log upstream/main --oneline --since="1 week ago"

# 2. 의미있는 업데이트가 있다면
./sync_from_baseline.sh

# 3. 충돌 해결 후 테스트
flutter pub get
melos run pub_get_build
flutter test
flutter run

# 4. 문제없으면 푸시
git push origin main
```

---

## 방법 2: 공유 패키지 분리 (고급)

### 🎯 특징
- ✅ 코드 중복 제거
- ✅ 업데이트 시 충돌 거의 없음
- ✅ 여러 프로젝트 관리에 최적
- ⚠️ 초기 설정이 복잡함

### 📋 사용 방법

#### 1단계: Baseline 패키지 분리

```bash
# 1. GitLab에 새 저장소 생성
# - baseline-core (공유 패키지용)

# 2. Baseline 프로젝트에서 패키지만 추출
cd /path/to/baseline
mkdir baseline-core-temp
cp -r package baseline-core-temp/
cp pubspec.yaml baseline-core-temp/ # melos 설정 포함

cd baseline-core-temp
git init
git add .
git commit -m "Initial commit: Extract shared packages from baseline"
git remote add origin https://gitlab.com/your-org/baseline-core.git
git push -u origin main
```

#### 2단계: 새 프로젝트에서 공유 패키지 사용

```yaml
# shopping_app/pubspec.yaml
name: shopping_app

dependencies:
  # Baseline 공유 패키지 (Git Dependency)
  common_base:
    git:
      url: https://gitlab.com/your-org/baseline-core.git
      path: package/common/common_base
      ref: main  # 또는 특정 태그 (v1.0.0)
  
  common_model:
    git:
      url: https://gitlab.com/your-org/baseline-core.git
      path: package/common/common_model
      ref: main
  
  core_data:
    git:
      url: https://gitlab.com/your-org/baseline-core.git
      path: package/core/core_data
      ref: main
  
  # 프로젝트별 의존성
  flutter:
    sdk: flutter
```

#### 3단계: Baseline 업데이트 받기

```bash
# 방법 A: pubspec.yaml에서 버전 지정 (안정적)
# ref: v1.0.0 → ref: v1.1.0으로 변경 후
flutter pub get

# 방법 B: main 브랜치 사용 (최신 반영)
# ref: main 사용 시 자동으로 최신 버전 가져옴
flutter pub upgrade
```

### 🏗️ 프로젝트 구조

```
GitLab Organization
│
├── baseline-core (공유 저장소)
│   ├── package/
│   │   ├── common/
│   │   │   ├── common_base/
│   │   │   ├── common_model/
│   │   │   └── common_ui/
│   │   ├── core/
│   │   │   ├── core_data/
│   │   │   └── core_channel/
│   │   └── feature/
│   │       └── feature_server/
│   └── pubspec.yaml (melos 설정)
│
├── shopping-app (프로젝트 1)
│   ├── lib/
│   │   └── features/
│   │       └── shopping/
│   └── pubspec.yaml (baseline-core 참조)
│
├── delivery-app (프로젝트 2)
│   ├── lib/
│   │   └── features/
│   │       └── delivery/
│   └── pubspec.yaml (baseline-core 참조)
│
└── social-app (프로젝트 3)
    ├── lib/
    │   └── features/
    │       └── social/
    └── pubspec.yaml (baseline-core 참조)
```

### 💡 버전 관리 전략

```bash
# baseline-core 저장소에서

# 1. 개발 중: main 브랜치 사용
git checkout main
# 개발...
git commit -m "feat: Add new feature"
git push origin main

# 2. 안정화: 태그로 버전 릴리스
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0

# 3. 프로젝트에서 버전 선택
# 안정적인 운영: ref: v1.0.0
# 최신 개발: ref: main
```

---

## 비교표

| 구분 | 방법 1: Fork + Upstream | 방법 2: 패키지 분리 |
|------|------------------------|-------------------|
| **설정 난이도** | ⭐ 쉬움 | ⭐⭐⭐ 복잡 |
| **초기 시간** | 5분 | 30분 |
| **업데이트 난이도** | ⭐⭐ 중간 (충돌 가능) | ⭐ 쉬움 (자동) |
| **커스터마이징** | ⭐⭐⭐ 자유로움 | ⭐⭐ 제한적 |
| **코드 중복** | 있음 (각 프로젝트별) | 없음 (공유) |
| **적합한 경우** | 1-3개 프로젝트 | 4개 이상 프로젝트 |
| **충돌 가능성** | 높음 | 낮음 |
| **Git 히스토리** | 복잡 (merge 기록) | 깔끔 |

## 🎯 권장 선택 기준

### 방법 1 선택 (Fork + Upstream)
- 프로젝트가 1-3개 정도
- 각 프로젝트마다 많은 커스터마이징 필요
- 빠르게 시작하고 싶음
- Git 충돌 해결에 익숙함

### 방법 2 선택 (패키지 분리)
- 프로젝트가 4개 이상 예상됨
- 공통 코드의 일관성이 중요
- 업데이트를 자주 받아야 함
- 팀이 여러 프로젝트를 동시 관리

## 🔄 혼합 전략 (Best Practice)

실무에서는 두 방법을 혼합해서 사용하는 것이 가장 효과적입니다:

```bash
# 1. 처음에는 방법 1로 시작 (빠른 진행)
./setup_new_project_with_upstream.sh project1 com.company.project1 <url>

# 2. 프로젝트가 3개 이상이 되면
#    공통 패키지를 방법 2로 분리

# 3. 각 프로젝트는 방법 1 유지 + 공통 패키지만 Git dependency로 사용
```

### 혼합 구조 예시

```yaml
# project1/pubspec.yaml
dependencies:
  # 공유 패키지 (방법 2)
  common_base:
    git:
      url: https://gitlab.com/org/baseline-core.git
      path: package/common/common_base
  
  # 프로젝트별 로컬 패키지 (방법 1)
  # lib/features/... 에 직접 구현
```

---

## 📚 추가 리소스

### Git 충돌 해결 가이드

```bash
# 충돌 발생 시
git status  # 충돌 파일 확인

# 1. 수동 해결
# - 파일을 열어서 <<<<<<, ======, >>>>>> 부분 수정
# - 원하는 코드만 남기기

# 2. 전략 선택
git checkout --ours conflicted_file.dart   # 내 변경사항 우선
git checkout --theirs conflicted_file.dart # baseline 변경사항 우선

# 3. 해결 완료
git add .
git commit -m "Resolve merge conflicts"
```

### CI/CD 자동화

```yaml
# .gitlab-ci.yml
# 매일 baseline 업데이트 체크
check-baseline-updates:
  only:
    - schedules
  script:
    - git fetch upstream
    - |
      if [ "$(git rev-list HEAD..upstream/main --count)" -gt 0 ]; then
        echo "New updates available from baseline!"
        # Slack 알림 등
      fi
```

---

## ❓ FAQ

**Q: Baseline 업데이트를 안 받으면 안 되나요?**
A: 아니요. 각 프로젝트는 독립적이므로 업데이트는 선택사항입니다. 보안 패치나 중요한 기능만 선택적으로 가져올 수 있습니다.

**Q: 충돌이 너무 자주 발생해요.**
A: 프로젝트별 코드와 공통 코드를 더 명확히 분리하거나, 방법 2(패키지 분리)로 전환하는 것을 고려하세요.

**Q: 여러 프로젝트를 한 번에 업데이트할 수 있나요?**
A: 방법 2를 사용하면 baseline-core만 업데이트하고, 각 프로젝트에서 `flutter pub upgrade`로 한 번에 적용 가능합니다.

---

## 📞 지원

문제가 발생하면:
1. `git status`로 현재 상태 확인
2. `git log`로 이력 확인
3. 필요시 `git reset --hard`로 되돌리기
4. 팀 리드에게 문의

---

**작성일**: 2025-11-04
**버전**: 1.0.0

