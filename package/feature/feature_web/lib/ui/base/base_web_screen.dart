import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:common_base/screen/base_screen.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_resource/strings/urls.dart';
import 'package:common_ui/dialog/common_alert_dialog.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/common_toast.dart';
import 'package:common_util/handler/web_screen_handler.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';

abstract class BaseWebScreen extends BaseScreen {
  const BaseWebScreen({super.key, super.data, super.callback, this.handler});

  final Function(WebScreenHandler)? handler;
}

abstract class BaseWebScreenState<T extends BaseWebScreen>
    extends BaseScreenState<T>
    implements WebScreenHandler {
  var initOnPageFinished = false;
  dynamic data = null;

  late final URLRequest initialUrlRequest;
  InAppWebViewController? _controller;
  InAppWebViewController? popupWebViewController;

  InAppWebView get _inAppWebView => InAppWebView(
    initialSettings: _initialUserAgent == null
        ? null
        : (InAppWebViewSettings()..userAgent = _initialUserAgent),
    pullToRefreshController: _pullToRefreshController,
    windowId: windowId,
    initialUrlRequest: initialUrlRequest,
    onWebViewCreated: (controller) => onWebViewCreated(controller),
    onLoadStart: (_, uri) => onLoadStart(uri),
    onLoadStop: (controller, uri) {
      _pullToRefreshController?.endRefreshing();
      _updateStatusBarAreaColor(controller);
      onLoadStop(uri);
    },
    onProgressChanged: (_, percent) => onProgressChanged(percent),
    onLoadResourceWithCustomScheme: (_, request) =>
        onLoadResourceWithCustomScheme(request),
    shouldOverrideUrlLoading: (_, action) => shouldOverrideUrlLoading(action),
    onReceivedError: (_, request, error) {
      if (request.isForMainFrame ?? true) {
        _pullToRefreshController?.endRefreshing();
        if (showNetworkErrorView &&
            _networkErrorTypes.contains(error.type) &&
            mounted) {
          setState(() => _networkError = true);
        }
      }
      onReceivedError(request, error);
    },
    onReceivedHttpError: (_, request, response) =>
        onReceivedHttpError(request, response),
    onReceivedHttpAuthRequest: (_, challenge) =>
        onReceivedHttpAuthRequest(challenge),
    onJsAlert: (_, request) => onJsAlert(request),
    onJsConfirm: (_, request) => onJsConfirm(request),
    onDownloadStarting: (_, request) {
      onDownloadStartRequest(request);
      return null;
    },
    onUpdateVisitedHistory: (controller, uri, isReload) {
      _updateStatusBarAreaColor(controller); // SPA 화면 전환
      onUpdateVisitedHistory(uri, isReload);
    },
    onConsoleMessage: (_, message) => onConsoleMessage(message),
    onCreateWindow: (_, action) => onCreateWindow(action),
    onCloseWindow: (_) => onCloseWindow(),
  );

  /// 메인 웹 화면에 배치할 WebView. applyUserAgentBeforeFirstLoad면 UA 준비 전까지 빈 위젯.
  Widget get inAppWebView =>
      applyUserAgentBeforeFirstLoad && appendAppUserAgent && !_userAgentReady
      ? const SizedBox.shrink()
      : Stack(
          children: [
            _inAppWebView,
            if (_networkError) Positioned.fill(child: networkErrorView),
          ],
        );

  /// true면 네트워크 오류로 메인 페이지를 못 불러왔을 때 WebView 기본 오류 화면 대신 앱 안내 화면을 덮는다.
  bool get showNetworkErrorView => true;
  bool _networkError = false;

  // 연결·서버 도달·보안 연결 실패만 안내 화면 대상. 사용자 취소, 외부 앱 scheme 등은 제외한다.
  static final Set<WebResourceErrorType> _networkErrorTypes = {
    WebResourceErrorType.HOST_LOOKUP,
    WebResourceErrorType.CANNOT_CONNECT_TO_HOST,
    WebResourceErrorType.CANNOT_LOAD_FROM_NETWORK,
    WebResourceErrorType.CONNECTION_ABORTED,
    WebResourceErrorType.NETWORK_CONNECTION_LOST,
    WebResourceErrorType.NOT_CONNECTED_TO_INTERNET,
    WebResourceErrorType.TIMEOUT,
    WebResourceErrorType.SERVER_UNREACHABLE,
    WebResourceErrorType.DATA_NOT_ALLOWED,
    WebResourceErrorType.INTERNATIONAL_ROAMING_OFF,
    WebResourceErrorType.RESET,
    WebResourceErrorType.IO,
    WebResourceErrorType.FAILED_SSL_HANDSHAKE,
    WebResourceErrorType.SECURE_CONNECTION_FAILED,
  };

  /// 네트워크 오류 안내 화면. 프로젝트에서 override해 디자인을 바꿀 수 있다.
  Widget get networkErrorView => ColoredBox(
    color: Colors.white,
    child: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey.shade500),
              const SizedBox(height: 20),
              const Text(
                '페이지를 불러오지 못했습니다',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '네트워크 연결 상태를 확인한 뒤\n다시 시도해 주세요.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: retryAfterNetworkError,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// 안내 화면을 닫고 다시 불러온다. 실패하면 onReceivedError에서 다시 표시된다.
  Future<void> retryAfterNetworkError() async {
    setState(() => _networkError = false);
    final url = await _controller?.getUrl();
    if (url == null || url.scheme == 'about' || url.scheme == 'data') {
      await _controller?.loadUrl(urlRequest: initialUrlRequest);
    } else {
      await _controller?.reload();
    }
  }

  /// true면 첫 요청부터 앱 UA(기본UA/version=…/os=…/suffix)를 보낸다. 기본 false(기존: 생성 후 setSettings로 적용).
  /// 웹이 첫 페이지 요청의 UA로 앱을 식별하는 프로젝트에서 override한다.
  bool get applyUserAgentBeforeFirstLoad => false;

  /// false면 앱 정보를 UA에 붙이지 않고 WebView 기본 UA를 그대로 쓴다 (다른 설정은 같게 적용).
  /// 기본 true. 웹이 기본 UA를 기대하는 프로젝트(이관 전 UA를 바꾸지 않던 프로젝트)에서 override한다.
  bool get appendAppUserAgent => true;

  /// 당겨서 새로고침. 공통 기능이라 기본 true, 끄려면 프로젝트에서 false로 override한다.
  bool get enablePullToRefresh => true;
  PullToRefreshController? _pullToRefreshController;
  String? _initialUserAgent;
  bool _userAgentReady = false;

  String _appUserAgent(String defaultUA) =>
      '$defaultUA/'
      'version=${AppConfig.packageInfo.versionName}/'
      'os=${AppConfig.os}/'
      '$suffix';

  Future<void> _prepareInitialUserAgent() async {
    try {
      _initialUserAgent = _appUserAgent(
        await InAppWebViewController.getDefaultUserAgent(),
      );
    } catch (e) {
      BaseLog.debugLog('getDefaultUserAgent failed: $e'); // 실패 시 기존 방식(생성 후 적용)
    }
    if (mounted) setState(() => _userAgentReady = true);
  }

  Map<String, String> headers = {};

  /// 웹이 callHandler로 부르는 브리지 이름 (웹 계약). 프로젝트 웹이 다른 이름을 쓰면 override한다.
  String get javaScriptHandlerName => 'WebViewChannel';

  @override
  void initScreen() {
    if (applyUserAgentBeforeFirstLoad && appendAppUserAgent) {
      _prepareInitialUserAgent();
    }
    if (enablePullToRefresh) {
      _pullToRefreshController = PullToRefreshController(
        settings: PullToRefreshSettings(
          color: Colors.grey.shade400,
          backgroundColor: Colors.transparent,
        ),
        onRefresh: () async {
          // iOS는 reload가 새로고침 표시를 끝내지 못하는 경우가 있어 현재 URL을 다시 로드한다.
          if (Platform.isIOS) {
            final url = await _controller?.getUrl();
            if (url != null) {
              await _controller?.loadUrl(urlRequest: URLRequest(url: url));
              return;
            }
          }
          await _controller?.reload();
        },
      );
    }
    if (widget.handler != null) {
      widget.handler!(this);
    }
    data = widget.data;

    initWebScreen();

    setInitialUrlRequest();
  }

  @override
  void disposeScreen() {
    disposeWebScreen();
  }

  @override
  void sendBridge({required dynamic data, bool isPostMessage = true}) {
    // 웹 계약: postMessage("<data.toString()>") 형식. 모든 하위 프로젝트 웹이 이 형식에 의존하므로 변경 금지.
    _evaluateJavascript(data.toString(), isPostMessage);
  }

  @override
  Future<void> onBackPressed() async {
    if (_controller == null) return;

    // FIXME Bridge
    // sendBridge(
    //   data: BridgeData(
    //     key: SendBridgeKey.onBackPress.key,
    //   ).toJson(),
    // );

    // 메인 URL에서는 히스토리가 있어도 뒤로 가지 않고 종료 안내를 띄운다.
    if (await _controller!.canGoBack() &&
        !_isMainUrl((await _controller?.getUrl())?.toString())) {
      _controller?.goBack();
    } else {
      checkFinishApp((result) {
        if (!result) {
          CommonToast.makeToast(suggestBackPressed);
        }
      });
    }
  }

  void initWebScreen();

  // 웹 상단 배경색. 상태바 영역을 이 색으로 칠하고 아이콘 색을 맞춘다. 읽지 못하면 화면 배경색.
  Color? _webTopColor;

  @override
  Color get statusBarAreaColor => _webTopColor ?? backgroundColor;

  // theme-color 메타 태그 → 상단 중앙 요소부터 부모로 올라가며 첫 불투명 배경색 → body 배경색 순서로 찾는다.
  static const _topColorScript =
      "(function(){"
      "var m=document.querySelector('meta[name=\"theme-color\"]');"
      "if(m&&m.content)return m.content;"
      "var e=document.elementFromPoint(window.innerWidth/2,1)||document.body;"
      "while(e){var c=getComputedStyle(e).backgroundColor;"
      "if(c&&c!=='transparent'&&c!=='rgba(0, 0, 0, 0)')return c;e=e.parentElement;}"
      "return document.body?getComputedStyle(document.body).backgroundColor:null;"
      "})()";

  // _controller는 onWebViewCreated의 비동기 처리 후에 할당되므로 콜백이 넘겨준 controller를 쓴다.
  Future<void> _updateStatusBarAreaColor(
    InAppWebViewController controller,
  ) async {
    try {
      final result = await controller.evaluateJavascript(
        source: _topColorScript,
      );
      final color = _parseCssColor(result?.toString());
      if (mounted && color != null && color != _webTopColor) {
        setState(() => _webTopColor = color);
      }
    } catch (e) {
      BaseLog.debugLog('statusBarAreaColor: $e');
    }
  }

  // #rgb, #rrggbb, rgb(r, g, b), rgba(r, g, b, a) 지원. 투명(a=0)은 무시한다.
  static Color? _parseCssColor(String? value) {
    if (value == null) return null;
    final v = value.trim().toLowerCase();
    if (v.startsWith('#')) {
      var hex = v.substring(1);
      if (hex.length == 3) hex = hex.split('').map((c) => '$c$c').join();
      if (hex.length != 6) return null;
      final rgb = int.tryParse(hex, radix: 16);
      return rgb == null ? null : Color(0xFF000000 | rgb);
    }
    final m = RegExp(r'rgba?\(([^)]+)\)').firstMatch(v);
    if (m == null) return null;
    final parts = m.group(1)!.split(',').map((e) => e.trim()).toList();
    if (parts.length < 3) return null;
    final r = int.tryParse(parts[0]),
        g = int.tryParse(parts[1]),
        b = int.tryParse(parts[2]);
    if (r == null || g == null || b == null) return null;
    if (parts.length >= 4 && (double.tryParse(parts[3]) ?? 1) == 0) return null;
    return Color.fromARGB(255, r, g, b);
  }

  // 끝 슬래시 유무만 다른 URL은 같은 것으로 본다.
  bool _isMainUrl(String? url) {
    String normalize(String v) =>
        v.endsWith('/') ? v.substring(0, v.length - 1) : v;
    return url != null && normalize(url) == normalize(AppConfig.mainUrl);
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
    // 캐시, 저장소 사용
    incognito: false,
    // 서트파티 쿠키 허용
    thirdPartyCookiesEnabled: true,
    // 텍스트 선택 기준 설정
    selectionGranularity: SelectionGranularity.DYNAMIC,
    // 새창 열기 허용
    supportMultipleWindows: true,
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
    isInspectable: true,
  );

  void disposeWebScreen() {}

  void setInitialUrlRequest();

  int? get windowId => null;

  void onWebViewCreated(InAppWebViewController controller) async {
    BaseLog.debugLog('onWebViewCreated: ${controller.platform}');
    // controller 할당과 브리지 handler 등록은 await 전에 한다.
    // 이전에는 UA 조회를 기다린 뒤에 해서, 빠른 페이지는 onLoadStop·초기 브리지 호출이 먼저 와
    // sendBridge가 무시되거나 웹의 callHandler가 실패할 수 있었다.
    _controller = controller;
    controller.addJavaScriptHandler(
      handlerName: javaScriptHandlerName,
      callback: (args) => addJavaScriptHandlerCallback(args.first),
    );
    // 전체 설정을 initialSettings로 넣으면 Android에서 당겨서 새로고침이 동작하지 않아 생성 후 적용한다.
    if (!appendAppUserAgent) {
      controller.setSettings(settings: _inAppWebViewSettings);
      return;
    }
    final defaultUA = await controller.evaluateJavascript(
      source: 'navigator.userAgent',
    );
    controller.setSettings(
      settings: _inAppWebViewSettings
        // 이미 초기 UA를 넣었으면 같은 값을 유지한다 (navigator.userAgent에 앱 정보가 이미 붙어 있음)
        ..userAgent = _initialUserAgent ?? _appUserAgent('$defaultUA'),
    );
    BaseLog.debugLog(
      'onWebViewCreated.userAgent: ${(await controller.getSettings())?.userAgent}',
    );
  }

  Future<dynamic> addJavaScriptHandlerCallback(dynamic data) async {
    BaseLog.debugLog('addJavaScriptHandlerCallback: $data');
  }

  // 네트워크 오류 등 페이지 로드 실패 (프로젝트에서 override해 오류 화면 처리 가능)
  void onReceivedError(WebResourceRequest request, WebResourceError error) {
    BaseLog.debugLog(
      'onReceivedError: request: ${request.url}, error: ${error.description}',
    );
  }

  void onLoadStart(WebUri? uri) {
    BaseLog.debugLog('onLoadStart: ${uri?.path}');
  }

  void onProgressChanged(int percent) {
    BaseLog.debugLog('onProgressChanged: $percent');
  }

  void onLoadStop(WebUri? uri) {
    BaseLog.debugLog('onLoadStop: ${uri?.path}');
  }

  Future<CustomSchemeResponse?> onLoadResourceWithCustomScheme(
    WebResourceRequest request,
  ) async {
    BaseLog.debugLog('onLoadResourceWithCustomScheme: ${request.url}');
    return null;
  }

  Future<NavigationActionPolicy?> shouldOverrideUrlLoading(
    NavigationAction action,
  ) async {
    BaseLog.debugLog('shouldOverrideUrlLoading: ${action.request}');
    return NavigationActionPolicy.ALLOW;
  }

  void onReceivedHttpError(
    WebResourceRequest request,
    WebResourceResponse response,
  ) {
    BaseLog.debugLog(
      'onReceivedHttpError: request: ${request.url}, response: ${response.data}',
    );
  }

  Future<HttpAuthResponse?> onReceivedHttpAuthRequest(
    URLAuthenticationChallenge challenge,
  ) async {
    BaseLog.debugLog('onReceivedHttpAuthRequest: ${challenge.protectionSpace}');
    return null;
  }

  Future<JsAlertResponse?> onJsAlert(JsAlertRequest request) async {
    BaseLog.debugLog('onJsAlert: ${request.message}');
    return null;
  }

  Future<JsConfirmResponse?> onJsConfirm(JsConfirmRequest request) async {
    BaseLog.debugLog('onJsConfirm: ${request.message}');
    return JsConfirmResponse();
  }

  void onDownloadStartRequest(DownloadStartRequest request) {
    BaseLog.debugLog('onDownloadStartRequest: ${request.url}');
  }

  void onUpdateVisitedHistory(WebUri? uri, bool? isReload) {
    BaseLog.debugLog('onUpdateVisitedHistory: ${uri?.path}');
  }

  /// 웹이 window.close()를 호출함. 새 창을 화면으로 띄우는 프로젝트는 override해 화면을 닫는다.
  void onCloseWindow() {
    BaseLog.debugLog('onCloseWindow');
  }

  void onConsoleMessage(ConsoleMessage message) {
    BaseLog.debugLog('onConsoleMessage: ${message.message}');
  }

  Future<bool?> onCreateWindow(CreateWindowAction action) async {
    BaseLog.debugLog('onCreateWindow: ${action.request.url}');
    return true;
  }

  void loadUrl(String url) {
    try {
      _controller?.loadUrl(urlRequest: getUrlRequest(url));
    } catch (e) {
      BaseLog.debugLog('loadUrl: $e');
    }
  }

  Future<void> get reload async => await _controller?.reload();

  Future<void> get stopLoading async => await _controller?.stopLoading();

  Future<String?> get getHtml async => await _controller?.getHtml();

  void _evaluateJavascript(String data, bool isPostMessage) {
    final javaScript = isPostMessage ? 'postMessage("$data")' : data;
    BaseLog.debugLog('_evaluateJavascript: $javaScript');
    _controller
        ?.evaluateJavascript(source: javaScript)
        .whenComplete(() {
          BaseLog.debugLog('_evaluateJavascript.whenComplete');
        })
        .onError((e, s) {
          BaseLog.debugLog('_evaluateJavascript.onError: $e');
        });
  }

  Future<CallAsyncJavaScriptResult?> callAsyncJavascript(
    String functionBody,
  ) async => await _controller?.callAsyncJavaScript(functionBody: functionBody);

  URLRequest getUrlRequest(
    String url, {
    Map<String, String>? headers,
    String? method,
    Uint8List? body,
  }) => URLRequest(
    url: WebUri.uri((Uri.parse(url))),
    method: method,
    body: body,
    headers: headers,
  );

  Future<void> showErrorDialog(String? error) async {
    showAlertDialog(dialog: CommonAlertDialog(content: error ?? commonError));
  }

  String? extractValueByLabel(String html, String label) {
    final regex = RegExp(
      '<td>\\s*${RegExp.escape(label)}\\s*<\\/td>\\s*<td>([^<]*)<\\/td>',
      caseSensitive: false,
    );
    final match = regex.firstMatch(html);
    return match?.group(1)?.trim();
  }
}
