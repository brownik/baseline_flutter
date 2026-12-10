# 🚀 Baseline 빠른 시작 가이드

## 새 프로젝트 만들기 (5분 완성)

### 1️⃣ GitLab에 새 프로젝트 생성
- GitLab에서 빈 프로젝트 생성
- URL 복사: `https://gitlab.com/your-org/new-project.git`

### 2️⃣ 스크립트 실행

```bash
cd /path/to/baseline

# 새 프로젝트 생성 (자동으로 모든 설정 완료)
./setup_new_project_with_upstream.sh \
  new_project_name \
  com.company.newproject \
  https://gitlab.com/your-org/new-project.git
```

### 3️⃣ Firebase 설정 (필요한 경우)

```bash
cd ../new_project_name

# Firebase Console에서 다운로드한 파일 복사
cp ~/Downloads/google-services.json android/app/
cp ~/Downloads/GoogleService-Info.plist ios/Runner/
```

### 4️⃣ 의존성 설치 및 실행

```bash
# 의존성 설치
flutter clean
flutter pub get
cd ios && pod install && cd ..
melos run pub_get_build

# 실행
flutter run
```

---

## Baseline 업데이트 받기

```bash
cd /path/to/your-project

# 업데이트 동기화 스크립트 실행
./sync_from_baseline.sh

# 옵션 선택:
# 1. 자동 병합 (모든 업데이트)
# 2. 리베이스 (깔끔한 히스토리)
# 3. 체리픽 (특정 커밋만)
```

---

## 명령어 참고

### 수동으로 Baseline 확인
```bash
# upstream 업데이트 체크
git fetch upstream
git log upstream/main --oneline -10

# 차이점 확인
git diff main upstream/main
```

### 충돌 해결
```bash
# 충돌 파일 확인
git status

# 내 변경사항 우선
git checkout --ours <file>

# baseline 변경사항 우선
git checkout --theirs <file>

# 해결 완료
git add .
git commit
```

### 업데이트 취소
```bash
# 마지막 merge 취소
git reset --hard HEAD~1

# 특정 커밋으로 되돌리기
git reset --hard <commit-hash>
```

---

## 📖 상세 가이드

더 자세한 내용은 [BASELINE_USAGE_GUIDE.md](./BASELINE_USAGE_GUIDE.md) 참고

---

## 💡 팁

### 프로젝트 구조 권장사항
```
lib/
├── core/           # baseline 관리 (수정 자제)
├── shared/         # baseline 관리 (수정 자제)
└── features/       # 프로젝트별 자유롭게 개발
    └── my_feature/
```

### 정기 업데이트 체크
```bash
# 매주 또는 매월
git fetch upstream
git log upstream/main --since="1 week ago"

# 중요한 업데이트가 있으면
./sync_from_baseline.sh
```

---

## ⚠️ 주의사항

1. **Firebase 설정**: 각 프로젝트마다 별도 Firebase 프로젝트 생성 필요
2. **서명 키**: `android/key.properties.example`을 `android/key.properties`로 복사 후 값 입력 (git 제외)
3. **패키지명**: 각 프로젝트마다 고유한 패키지명 사용
4. **테스트**: 업데이트 후 반드시 테스트 실행

---

## 🆘 문제 해결

### 스크립트 실행 권한 오류
```bash
chmod +x setup_new_project_with_upstream.sh
chmod +x sync_from_baseline.sh
```

### upstream이 없다는 오류
```bash
git remote add upstream <baseline-repository-url>
```

### 빌드 오류
```bash
flutter clean
flutter pub get
melos run pub_get_build
```

---

**더 많은 정보**: [BASELINE_USAGE_GUIDE.md](./BASELINE_USAGE_GUIDE.md)

