#!/bin/bash

# Flutter Baseline Project Rename Script
# 새 프로젝트 이름과 패키지명으로 변경하는 스크립트

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 사용법 출력
usage() {
    echo -e "${YELLOW}사용법:${NC}"
    echo "  $0 <새_프로젝트명> <새_패키지명>"
    echo ""
    echo -e "${YELLOW}예시:${NC}"
    echo "  $0 my_app com.company.myapp"
    echo ""
    echo -e "${YELLOW}설명:${NC}"
    echo "  새_프로젝트명: 영문 소문자, 언더스코어만 사용 (예: my_app)"
    echo "  새_패키지명: 도메인 역순 표기법 (예: com.company.myapp)"
    exit 1
}

# 인자 확인
if [ $# -ne 2 ]; then
    usage
fi

NEW_PROJECT_NAME=$1
NEW_PACKAGE_NAME=$2

# 패키지명을 경로로 변환 (com.company.myapp -> com/company/myapp)
NEW_PACKAGE_PATH=$(echo $NEW_PACKAGE_NAME | tr '.' '/')

# 기존 값
OLD_PROJECT_NAME="baseline"
OLD_PACKAGE_NAME="com.brownik.baseline"
OLD_PACKAGE_PATH="com/brownik/baseline"

echo -e "${GREEN}🚀 프로젝트 이름 변경 시작${NC}"
echo ""
echo -e "${YELLOW}변경 정보:${NC}"
echo "  프로젝트명: $OLD_PROJECT_NAME → $NEW_PROJECT_NAME"
echo "  패키지명: $OLD_PACKAGE_NAME → $NEW_PACKAGE_NAME"
echo ""

# 확인
read -p "계속 진행하시겠습니까? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}취소되었습니다.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}📝 파일 내용 변경 중...${NC}"

# 1. 루트 pubspec.yaml
echo "  ✓ pubspec.yaml"
sed -i '' "s/name: $OLD_PROJECT_NAME/name: $NEW_PROJECT_NAME/g" pubspec.yaml
sed -i '' "s/description: \"BaseLine of Flutter\"/description: \"$NEW_PROJECT_NAME Flutter App\"/g" pubspec.yaml

# 2. Android 설정
echo "  ✓ android/settings.gradle.kts"
sed -i '' "s/rootProject.name = \"$OLD_PROJECT_NAME\"/rootProject.name = \"$NEW_PROJECT_NAME\"/g" android/settings.gradle.kts

echo "  ✓ android/app/build.gradle.kts"
sed -i '' "s/namespace = \"$OLD_PACKAGE_NAME\"/namespace = \"$NEW_PACKAGE_NAME\"/g" android/app/build.gradle.kts
# 프로젝트 고유 값은 android/project.properties (applicationId, 앱 이름, APK 이름)
sed -i '' -e "s/^applicationId=.*/applicationId=$NEW_PACKAGE_NAME/" -e "s/^appLabel=.*/appLabel=$NEW_PROJECT_NAME/" -e "s/^apkName=.*/apkName=$NEW_PROJECT_NAME/" android/project.properties

# 3. iOS Bundle Identifier
echo "  ✓ ios/Runner.xcodeproj/project.pbxproj"
# 번들 ID와 표시 이름은 ios/Flutter/Project.xcconfig
sed -i '' -e "s/^PRODUCT_BUNDLE_IDENTIFIER = .*/PRODUCT_BUNDLE_IDENTIFIER = $NEW_PACKAGE_NAME/" -e "s/^APP_DISPLAY_NAME = .*/APP_DISPLAY_NAME = $NEW_PROJECT_NAME/" -e "s/^APP_BUNDLE_NAME = .*/APP_BUNDLE_NAME = $NEW_PROJECT_NAME/" ios/Flutter/Project.xcconfig

# 4. Android 패키지 디렉토리 구조 변경
if [ -d "android/app/src/main/kotlin/$OLD_PACKAGE_PATH" ]; then
    echo "  ✓ Android Kotlin 패키지 디렉토리 구조 변경"
    
    # 새 디렉토리 생성
    mkdir -p "android/app/src/main/kotlin/$NEW_PACKAGE_PATH"
    
    # 파일 이동
    cp -r android/app/src/main/kotlin/$OLD_PACKAGE_PATH/* "android/app/src/main/kotlin/$NEW_PACKAGE_PATH/"
    
    # Kotlin 파일 내용 변경
    find "android/app/src/main/kotlin/$NEW_PACKAGE_PATH" -name "*.kt" -type f -exec perl -pi -e "s/\\Q$OLD_PACKAGE_NAME\\E(?!\\.core)/$NEW_PACKAGE_NAME/g" {} \;
    
    # 기존 디렉토리 삭제
    rm -rf android/app/src/main/kotlin/com/brownik
fi

# 5. AndroidManifest.xml
if [ -f "android/app/src/main/AndroidManifest.xml" ]; then
    echo "  ✓ android/app/src/main/AndroidManifest.xml"
    perl -pi -e "s/\\Q$OLD_PACKAGE_NAME\\E(?!\\.core)/$NEW_PACKAGE_NAME/g" android/app/src/main/AndroidManifest.xml
fi

# 6. Dart import 경로 변경 (모든 .dart 파일)
echo "  ✓ Dart import 경로 변경"
find lib -name "*.dart" -type f -exec sed -i '' "s/package:$OLD_PROJECT_NAME/package:$NEW_PROJECT_NAME/g" {} \;

# 7. .iml 파일명 변경
if [ -f "melos_baseline.iml" ]; then
    echo "  ✓ IntelliJ 설정 파일"
    mv "melos_baseline.iml" "melos_${NEW_PROJECT_NAME}.iml" 2>/dev/null || true
fi

echo ""
echo -e "${GREEN}✅ 파일 변경 완료!${NC}"
echo ""
echo -e "${YELLOW}📋 다음 단계를 수동으로 진행해주세요:${NC}"
echo ""
echo "1. Firebase 설정 (필요한 경우):"
echo "   - android/app/google-services.json"
echo "   - ios/Runner/GoogleService-Info.plist"
echo "   위 파일들을 새 프로젝트용으로 교체해주세요."
echo ""
echo "2. Android 서명 키 (Release 빌드용):"
echo "   - android/key.properties.example을 android/key.properties로 복사 후 값 입력 (git 제외 파일)"
echo "   - keystore 파일은 android/app/keystore/에 둔다 (git 제외)"
echo ""
echo "2-1. 프로젝트별로 채워야 하는 값 (baseline에는 빈 값/FIXME로 남아 있음):"
echo "   - package/common/common_resource/lib/strings/urls.dart (androidBundleId, iOSBundleId, appleStoreId)"
echo "   - package/common/common_util/lib/app_config.dart (contextPath, imageDownloadPath)"
echo "   - android/app/src/main/res/values/strings.xml (app_name, kakao_app_key, scheme, 네이버 client_*)"
echo "   - ios/Runner/Info.plist (CFBundleDisplayName, KAKAO_APP_KEY, Nid*, CFBundleURLSchemes)"
echo "   - ios/Runner/PrivacyInfo.xcprivacy (App Store Connect 개인정보 라벨과 일치하도록)"
echo ""
echo "3. 의존성 재설치:"
echo "   cd $(pwd)"
echo "   flutter clean"
echo "   flutter pub get"
echo "   cd ios && pod install && cd .."
echo ""
echo "4. 빌드 파일 재생성 (Melos 사용):"
echo "   melos run pub_get_build"
echo ""
echo -e "${GREEN}🎉 프로젝트 이름 변경 스크립트 실행 완료!${NC}"

