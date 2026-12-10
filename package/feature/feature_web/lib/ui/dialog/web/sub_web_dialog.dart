import 'dart:convert';

import 'package:common_base/view/dialog/base_dialog.dart';
import 'package:common_resource/image/icon_images.dart';
import 'package:common_ui/button/common_elevated_button.dart';
import 'package:common_util/base_log.dart';
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit.dart';

class SubWebDialog<T> extends BaseDialog {
  SubWebDialog({super.key, required this.windowId});

  final int windowId;

  @override
  bool get fullScreen => true;

  @override
  bool get backPressEnable => true;

  late final InAppWebViewController? _controller;

  @override
  Widget childWidget(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OpenExternalLinkCubit, OpenExternalLinkCubitState>(
          listener: (_, state) {},
        ),
      ],
      child: Column(
        children: [
          Container(
            child: Align(
              alignment: Alignment.topRight,
              child: CommonElevatedButton(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: IconImages.getIconImage(IconImages.btnCloseBlack),
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          Expanded(
            child: InAppWebView(
              windowId: windowId,
              onWebViewCreated: (controller) async {
                _controller = controller
                  ..setSettings(settings: _inAppWebViewSettings);
              },
              onLoadStop: (controller, uri) async {
                BaseLog.debugLog('onLoadStop: $uri');
                if (uri != null) {
                  if (uri.path.contains('/api/nice/checkPlusSuccess')) {
                    final html = await _controller?.getHtml();
                    if (html != null) {
                      final regex = RegExp(
                        r'postMessage\(\s*(\{.*?\})\s*,',
                        dotAll: true,
                      );
                      final match = regex.firstMatch(html);
                      if (match == null) {
                        Navigator.of(context).pop();
                      } else {
                        var raw = match.group(1)!;
                        raw = raw.replaceAllMapped(
                          RegExp(r"(\w+)\s*:"),
                          (m) => '"${m[1]}":',
                        );
                        raw = raw.replaceAll("'", '"');
                        final data = jsonDecode(raw);
                        Navigator.of(context).pop(data);
                      }
                    }
                  }
                }
              },
              shouldOverrideUrlLoading: (_, action) async {
                BaseLog.debugLog('shouldOverrideUrlLoading: ${action.request}');

                return NavigationActionPolicy.ALLOW;
              },
            ),
          ),
        ],
      ),
    );
  }

  InAppWebViewSettings get _inAppWebViewSettings => InAppWebViewSettings(
    /*** Common ***/
    // javascript
    javaScriptEnabled: true,
    // window.open()
    javaScriptCanOpenWindowsAutomatically: true,
    // 자동 미디어 재생
    mediaPlaybackRequiresUserGesture: false,
    // url 로드 전 앱에서 처리 가능
    useShouldOverrideUrlLoading: true,
    // 다운로드 시작 이벤트
    useOnDownloadStart: true,
    // 줌 기능
    supportZoom: false,
    // 세로 스크롤바
    verticalScrollBarEnabled: true,
    // 가로 스크롤바
    horizontalScrollBarEnabled: true,
    // DOM 저장소
    domStorageEnabled: true,
    // 웹뷰 로드 시 캐시 삭제
    clearCache: false,
    // 캐시, 저장소 사용
    incognito: false,
    // 서트파티 쿠키 허용
    thirdPartyCookiesEnabled: true,
    // 텍스트 선택 기준 설정
    selectionGranularity: SelectionGranularity.DYNAMIC,
    // 새창 열기 허용
    supportMultipleWindows: false,
    // Scheme 요청 가로채기
    // resourceCustomSchemes: ['intent'],
    /*** Android ***/
    // file:// 경로에서 다른 file:// 접근
    allowFileAccessFromFileURLs: true,
    // file:// 경로에서 http(s) 접근
    allowUniversalAccessFromFileURLs: true,
    // 줌 컨트롤 ui 사용
    builtInZoomControls: false,
    // 줌 컨트롤 화면에 표시
    displayZoomControls: false,
    // web SQL DB
    databaseEnabled: true,
    // 앱과 웹뷰 간 쿠키 공유
    sharedCookiesEnabled: true,
    // https에서 http 자원 로드 여부
    mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
    // 하이브리드 컴포지션
    useHybridComposition: true,
    /*** iOS ***/
    // 미디어가 전체 화면이 아닌 인라인으로 재생
    allowsInlineMediaPlayback: true,
    // 스와이프로 이동
    allowsBackForwardNavigationGestures: true,
    // long touch 링크 미리보기
    allowsLinkPreview: true,
    // 웹 콘텐츠를 모바일/데스크탑 선택
    preferredContentMode: UserPreferredContentMode.MOBILE,
    // 피싱 등 악성 사이트 경고 표시
    isFraudulentWebsiteWarningEnabled: true,
    // 웹 페이지 점진적 렌더링
    suppressesIncrementalRendering: false,
    // Safari Technology Preview debugging
    isInspectable: false,
  );
}
