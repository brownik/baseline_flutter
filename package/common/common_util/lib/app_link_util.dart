import 'dart:async';

import 'package:app_links/app_links.dart';

class AppLinkUtil {
  static final AppLinks _appLinks = AppLinks();

  static Future<Uri?> get getInitialLink async =>
      await _appLinks.getInitialLink();

  static Uri? initialLink;

  static StreamSubscription<Uri> streamAppLink({
    required Function(Uri) listen,
    Function(dynamic)? onError,
    bool cancelOnError = false,
    Function()? onDone,
  }) =>
      _appLinks.uriLinkStream.listen(
        (uri) {
          listen(uri);
        },
        onError: (err) {
          if (onError != null) {
            onError(err);
          }
        },
        cancelOnError: cancelOnError,
        onDone: () {
          if (onDone != null) {
            onDone();
          }
        },
      );
}
