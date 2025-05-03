import 'package:url_launcher/url_launcher.dart';

class IntentUtils {
  static Future<bool> openURL({
    required Uri url,
    bool inApp = false,
    LaunchMode mode = LaunchMode.inAppWebView,
  }) async {
    return !await launchUrl(url, mode: mode);
  }
}

// _openUrl(Uri url) async {
//   if (!await launchUrl(UrlConstants.termsOfUseUrl, mode: LaunchMode.inAppWebView)) {
//     logE("Could Not launch the url.");
//   }
// }