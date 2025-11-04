abstract class WebScreenHandler {
  void sendBridge({
    required Map<String, dynamic> data,
    bool isPostMessage = true,
  }) {}

  void onBackPressed() {}
}
