import 'dart:io';

import 'package:common_resource/strings/urls.dart';
import 'package:url_launcher/url_launcher.dart';

import 'launch_mode_type.dart';

Future<bool> openUrl({
  required String url,
  LaunchModeType type = LaunchModeType.defaultMode,
  Function()? failOpenUrl,
}) async {
  Uri uri = Uri.parse(url);
  final bool check = await canLaunchUrl(uri);
  if (check) {
    LaunchMode mode;
    switch (type) {
      case LaunchModeType.inAppMode:
        mode = LaunchMode.inAppWebView;
        break;
      case LaunchModeType.externalAppMode:
        mode = LaunchMode.externalApplication;
        break;
      default:
        mode = LaunchMode.platformDefault;
        break;
    }
    await launchUrl(
      uri,
      mode: mode,
    );
  } else {
    failOpenUrl?.call();
  }
  return check;
}

Future<void> openSliceUrl(String message, String contains) async => openUrl(
      url: message.substring(contains.length),
    );

Future<void> goStore({String? url}) async {
  String? result = url;
  if (url == null) {
    if (Platform.isAndroid) {
      result = appLinkAndroid;
    } else if (Platform.isIOS) {
      result = appLinkIOS;
    }
  }
  if (result == null) return; // Android/iOS 외 플랫폼
  await openUrl(url: result, type: LaunchModeType.externalAppMode);
}
