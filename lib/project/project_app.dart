// 프로젝트별 앱 설정 (프로젝트 소유, baseline은 최초 템플릿만 제공하고 이후 갱신하지 않음)
import 'package:baseline/app/app_contract.dart';

final projectApp = ProjectApp(
  // 시스템 글자 크기 무시 여부
  fixTextScale: false,
  // 앱 전체에 추가로 제공할 provider
  globalProviders: () => [],
);
