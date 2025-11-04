import 'package:flutter/foundation.dart';

class BaseLog {
  BaseLog.releaseLog(dynamic content) {
    debugPrint('BaseLog: $content');
  }

  BaseLog.debugLog(dynamic content) {
    if (kDebugMode) {
      debugPrint('BaseLog: $content');
    }
  }

  BaseLog.log(String title, dynamic content) {
    if (kDebugMode) {
      debugPrint('BaseLog.$title: $content');
    }
  }
}
