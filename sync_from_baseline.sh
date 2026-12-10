#!/bin/bash

# Baseline 저장소의 업데이트를 현재 프로젝트로 가져오는 스크립트

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}🔄 Baseline 업데이트 동기화${NC}"
echo ""

# upstream이 설정되어 있는지 확인
if ! git remote | grep -q "^upstream$"; then
    echo -e "${RED}❌ upstream이 설정되어 있지 않습니다.${NC}"
    echo ""
    echo -e "${YELLOW}다음 명령으로 upstream을 추가하세요:${NC}"
    echo "  git remote add upstream <baseline-repository-url>"
    exit 1
fi

UPSTREAM_URL=$(git config --get remote.upstream.url)
echo -e "${BLUE}Upstream:${NC} $UPSTREAM_URL"
echo ""

# 현재 브랜치 확인
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
echo -e "${BLUE}현재 브랜치:${NC} $CURRENT_BRANCH"
echo ""

# 작업 디렉토리가 깨끗한지 확인
if ! git diff-index --quiet HEAD --; then
    echo -e "${RED}⚠️  커밋되지 않은 변경사항이 있습니다.${NC}"
    echo ""
    echo "다음 중 하나를 선택하세요:"
    echo "  1. 변경사항 커밋: git add . && git commit -m 'message'"
    echo "  2. 변경사항 임시 저장: git stash"
    echo "  3. 변경사항 취소: git reset --hard"
    echo ""
    read -p "계속 진행하시겠습니까? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 프로젝트 소유 영역(lib/project) 보호용 merge 드라이버 등록 (.gitattributes 참고)
git config merge.ours.driver true

# upstream fetch
echo -e "${BLUE}📥 Baseline 최신 변경사항 가져오는 중...${NC}"
git fetch upstream

# upstream의 최근 커밋 표시
echo ""
echo -e "${YELLOW}Baseline의 최근 커밋들:${NC}"
git log upstream/main --oneline -10
echo ""

# 동기화 방법 선택
echo -e "${YELLOW}동기화 방법을 선택하세요:${NC}"
echo "  1. 자동 병합 (Merge) - 모든 변경사항 가져오기"
echo "  2. 리베이스 (Rebase) - 깔끔한 히스토리 유지"
echo "  3. 수동 선택 (Cherry-pick) - 특정 커밋만 선택"
echo "  4. 취소"
echo ""
read -p "선택 (1-4): " -n 1 -r CHOICE
echo ""

case $CHOICE in
    1)
        echo -e "${BLUE}🔀 자동 병합 시작...${NC}"
        if git merge upstream/main --no-edit; then
            echo -e "${GREEN}✅ 병합 완료!${NC}"
        else
            echo -e "${RED}⚠️  충돌이 발생했습니다.${NC}"
            echo ""
            echo "충돌 해결 방법:"
            echo "  1. 충돌 파일 확인: git status"
            echo "  2. 충돌 해결 후: git add ."
            echo "  3. 병합 완료: git commit"
            exit 1
        fi
        ;;
    
    2)
        echo -e "${BLUE}🔀 리베이스 시작...${NC}"
        if git rebase upstream/main; then
            echo -e "${GREEN}✅ 리베이스 완료!${NC}"
        else
            echo -e "${RED}⚠️  충돌이 발생했습니다.${NC}"
            echo ""
            echo "충돌 해결 방법:"
            echo "  1. 충돌 파일 확인: git status"
            echo "  2. 충돌 해결 후: git add ."
            echo "  3. 리베이스 계속: git rebase --continue"
            echo "  4. 리베이스 취소: git rebase --abort"
            exit 1
        fi
        ;;
    
    3)
        echo ""
        echo -e "${YELLOW}체리픽할 커밋 해시를 입력하세요 (여러 개는 공백으로 구분):${NC}"
        read -r COMMITS
        
        if [ -z "$COMMITS" ]; then
            echo -e "${RED}커밋이 지정되지 않았습니다.${NC}"
            exit 1
        fi
        
        echo -e "${BLUE}🍒 체리픽 시작...${NC}"
        if git cherry-pick $COMMITS; then
            echo -e "${GREEN}✅ 체리픽 완료!${NC}"
        else
            echo -e "${RED}⚠️  충돌이 발생했습니다.${NC}"
            echo ""
            echo "충돌 해결 방법:"
            echo "  1. 충돌 파일 확인: git status"
            echo "  2. 충돌 해결 후: git add ."
            echo "  3. 체리픽 계속: git cherry-pick --continue"
            echo "  4. 체리픽 취소: git cherry-pick --abort"
            exit 1
        fi
        ;;
    
    4)
        echo -e "${YELLOW}취소되었습니다.${NC}"
        exit 0
        ;;
    
    *)
        echo -e "${RED}잘못된 선택입니다.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}✅ Baseline 동기화 완료!${NC}"
echo ""
echo -e "${YELLOW}📋 다음 단계:${NC}"
echo ""
echo "  1. 변경사항 확인:"
echo "     git log --oneline -5"
echo "     git diff HEAD~1"
echo ""
echo "  2. 테스트:"
echo "     flutter pub get"
echo "     melos run pub_get_build"
echo "     flutter run"
echo ""
echo "  3. 푸시 (확인 후):"
echo "     git push origin $CURRENT_BRANCH"
echo ""
echo -e "${BLUE}💡 Tip:${NC}"
echo "  충돌이 자주 발생한다면, 프로젝트별 커스터마이징과"
echo "  공통 코드를 분리하는 것을 고려해보세요."

