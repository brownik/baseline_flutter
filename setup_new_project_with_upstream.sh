#!/bin/bash

# Baseline을 Fork하여 새 프로젝트를 만들고 업데이트를 받을 수 있도록 설정하는 스크립트

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    echo -e "${YELLOW}사용법:${NC}"
    echo "  $0 <새_프로젝트명> <새_패키지명> <새_프로젝트_git_url>"
    echo ""
    echo -e "${YELLOW}예시:${NC}"
    echo "  $0 shopping_app com.mycompany.shopping https://gitlab.com/your-org/shopping-app.git"
    echo ""
    echo -e "${YELLOW}전제조건:${NC}"
    echo "  - GitLab에 새 프로젝트가 생성되어 있어야 합니다"
    echo "  - 현재 baseline 프로젝트 디렉토리에서 실행해야 합니다"
    exit 1
}

if [ $# -ne 3 ]; then
    usage
fi

NEW_PROJECT_NAME=$1
NEW_PACKAGE_NAME=$2
NEW_GIT_URL=$3
NEW_PACKAGE_PATH=$(echo $NEW_PACKAGE_NAME | tr '.' '/')

OLD_PROJECT_NAME="baseline"
OLD_PACKAGE_NAME="com.brownik.baseline"
OLD_PACKAGE_PATH="com/brownik/baseline"

echo -e "${GREEN}🚀 Baseline 기반 새 프로젝트 생성 시작${NC}"
echo ""
echo -e "${YELLOW}설정 정보:${NC}"
echo "  프로젝트명: $NEW_PROJECT_NAME"
echo "  패키지명: $NEW_PACKAGE_NAME"
echo "  Git URL: $NEW_GIT_URL"
echo ""

read -p "계속 진행하시겠습니까? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}취소되었습니다.${NC}"
    exit 1
fi

# 1. 현재 디렉토리를 새 프로젝트 디렉토리로 복사
PARENT_DIR=$(dirname "$(pwd)")
NEW_PROJECT_DIR="$PARENT_DIR/$NEW_PROJECT_NAME"

echo ""
echo -e "${BLUE}📁 프로젝트 복사 중...${NC}"
cp -r "$(pwd)" "$NEW_PROJECT_DIR"
cd "$NEW_PROJECT_DIR"

# 2. Git 설정 변경
echo -e "${BLUE}🔧 Git 원격 저장소 설정 중...${NC}"

# 기존 origin을 upstream으로 변경
BASELINE_URL=$(git config --get remote.origin.url)
git remote rename origin upstream || true

# 새 프로젝트 origin 추가
git remote add origin "$NEW_GIT_URL"
# 프로젝트 소유 영역(lib/project) 보호용 merge 드라이버 등록 (.gitattributes 참고)
git config merge.ours.driver true

echo "  ✓ upstream: $BASELINE_URL (baseline 원본)"
echo "  ✓ origin: $NEW_GIT_URL (새 프로젝트)"

# 3. 프로젝트명 변경
echo ""
echo -e "${BLUE}📝 프로젝트명 및 패키지명 변경 중...${NC}"

# pubspec.yaml
sed -i '' "s/name: $OLD_PROJECT_NAME/name: $NEW_PROJECT_NAME/g" pubspec.yaml
sed -i '' "s/description: \"BaseLine of Flutter\"/description: \"$NEW_PROJECT_NAME Flutter App\"/g" pubspec.yaml

# Android
sed -i '' "s/rootProject.name = \"$OLD_PROJECT_NAME\"/rootProject.name = \"$NEW_PROJECT_NAME\"/g" android/settings.gradle.kts
sed -i '' "s/namespace = \"$OLD_PACKAGE_NAME\"/namespace = \"$NEW_PACKAGE_NAME\"/g" android/app/build.gradle.kts
# 프로젝트 고유 값은 android/project.properties (applicationId, 앱 이름, APK 이름)
sed -i '' -e "s/^applicationId=.*/applicationId=$NEW_PACKAGE_NAME/" -e "s/^appLabel=.*/appLabel=$NEW_PROJECT_NAME/" -e "s/^apkName=.*/apkName=$NEW_PROJECT_NAME/" android/project.properties

# iOS
# 번들 ID와 표시 이름은 ios/Flutter/Project.xcconfig
sed -i '' -e "s/^PRODUCT_BUNDLE_IDENTIFIER = .*/PRODUCT_BUNDLE_IDENTIFIER = $NEW_PACKAGE_NAME/" -e "s/^APP_DISPLAY_NAME = .*/APP_DISPLAY_NAME = $NEW_PROJECT_NAME/" -e "s/^APP_BUNDLE_NAME = .*/APP_BUNDLE_NAME = $NEW_PROJECT_NAME/" ios/Flutter/Project.xcconfig

# Android 패키지 구조
if [ -d "android/app/src/main/kotlin/$OLD_PACKAGE_PATH" ]; then
    mkdir -p "android/app/src/main/kotlin/$NEW_PACKAGE_PATH"
    cp -r android/app/src/main/kotlin/$OLD_PACKAGE_PATH/* "android/app/src/main/kotlin/$NEW_PACKAGE_PATH/"
    find "android/app/src/main/kotlin/$NEW_PACKAGE_PATH" -name "*.kt" -type f -exec perl -pi -e "s/\\Q$OLD_PACKAGE_NAME\\E(?!\\.core)/$NEW_PACKAGE_NAME/g" {} \;
    rm -rf android/app/src/main/kotlin/com/brownik
fi

# AndroidManifest.xml
if [ -f "android/app/src/main/AndroidManifest.xml" ]; then
    perl -pi -e "s/\\Q$OLD_PACKAGE_NAME\\E(?!\\.core)/$NEW_PACKAGE_NAME/g" android/app/src/main/AndroidManifest.xml
fi

# Dart imports
find lib -name "*.dart" -type f -exec sed -i '' "s/package:$OLD_PROJECT_NAME/package:$NEW_PROJECT_NAME/g" {} \;

# .iml 파일
if [ -f "melos_baseline.iml" ]; then
    mv "melos_baseline.iml" "melos_${NEW_PROJECT_NAME}.iml" 2>/dev/null || true
fi

echo "  ✓ 모든 파일 변경 완료"

# 4. Git 설정
echo ""
echo -e "${BLUE}📌 Git 설정 완료${NC}"

git checkout -b main 2>/dev/null || git checkout main

echo ""
echo -e "${GREEN}✅ 새 프로젝트 생성 완료!${NC}"
echo ""
echo -e "${YELLOW}📋 생성된 프로젝트 정보:${NC}"
echo "  위치: $NEW_PROJECT_DIR"
echo "  Remote 설정:"
echo "    - origin (새 프로젝트): $NEW_GIT_URL"
echo "    - upstream (baseline): $BASELINE_URL"
echo ""
echo -e "${YELLOW}🔄 Baseline 업데이트 받는 방법:${NC}"
echo ""
echo "  1. 일반 업데이트 (충돌 가능성 있음):"
echo "     cd $NEW_PROJECT_DIR"
echo "     git fetch upstream"
echo "     git merge upstream/main"
echo ""
echo "  2. 선택적 체리픽 (특정 커밋만):"
echo "     git fetch upstream"
echo "     git log upstream/main --oneline"
echo "     git cherry-pick <commit-hash>"
echo ""
echo "  3. 업데이트 스크립트 사용 (추천):"
echo "     ./sync_from_baseline.sh"
echo ""
echo -e "${YELLOW}📝 다음 작업을 진행하세요:${NC}"
echo ""
echo "  1. Git 커밋 및 푸시:"
echo "     cd $NEW_PROJECT_DIR"
echo "     git add ."
echo "     git commit -m \"feat: Initialize $NEW_PROJECT_NAME from baseline\""
echo "     git push -u origin main"
echo ""
echo "  2. Firebase 설정 파일 교체 (필요한 경우)"
echo "     - android/app/google-services.json"
echo "     - ios/Runner/GoogleService-Info.plist"
echo ""
echo "  3. Android 서명 키 설정 (android/key.properties.example → android/key.properties)"
echo ""
echo "  3-1. 프로젝트별로 채워야 하는 값 (baseline에는 빈 값/FIXME로 남아 있음):"
echo "     - package/common/common_resource/lib/strings/urls.dart (androidBundleId, iOSBundleId, appleStoreId)"
echo "     - package/common/common_util/lib/app_config.dart (contextPath, imageDownloadPath)"
echo "     - android/app/src/main/res/values/strings.xml (app_name, kakao_app_key, scheme, 네이버 client_*)"
echo "     - ios/Runner/Info.plist (CFBundleDisplayName, KAKAO_APP_KEY, Nid*, CFBundleURLSchemes)"
echo "     - ios/Runner/PrivacyInfo.xcprivacy (App Store Connect 개인정보 라벨과 일치하도록)"
echo ""
echo "  4. 의존성 재설치:"
echo "     flutter clean && flutter pub get"
echo "     cd ios && pod install && cd .."
echo "     melos run pub_get_build"
echo ""
echo -e "${GREEN}🎉 완료!${NC}"

