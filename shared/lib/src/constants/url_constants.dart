import '../../shared.dart';

class UrlConstants {
  const UrlConstants._();

  /// Url
  // static const termUrl = 'https://www.chatwork.com/';
  // static const lineApiBaseUrl = 'https://api.line.me/';
  // static const twitterApiBaseUrl = 'https://api.twitter.com/';
  // static const goongApiBaseUrl = 'https://rsapi.goong.io/';
  // static const firebaseStorageBaseUrl = 'https://firebasestorage.googleapis.com/';
   static const randomUserBaseUrl = 'https://randomuser.me/api/';
  //
   static const mockApiBaseUrl = 'https://api.jsonbin.io/';
  //
  // /// Path
  // static const remoteConfigPath = '/config/RemoteConfig.json';
  // static const settingsPath = '/mypage/settings';
  static Uri privacyPolicyUrl = Uri(scheme: 'https',host: 'www.example.com', path: 'privacy-policy');
  static Uri termsOfUseUrl = Uri(scheme: 'https',host: 'www.example.com', path: 'terms-of-use');

  static String get appApiBaseUrl {
    switch (EnvConstants.flavor) {
      case Flavor.develop:
        //return 'http://192.168.1.132:8002/api';
        return 'https://api.weego.in';
      //return 'https://sample-api-cloud-run-gateway-c7s5zzga.uc.gateway.dev/api';
        //return 'https://eb-backend-ty6hdjheyq-uc.a.run.app/api';
      case Flavor.qa:
        return 'https://dev-api-gateway-c7s5zzga.uc.gateway.dev/api';
        //return 'http://api.dev.nals.vn/api';
      case Flavor.staging:
        return 'http://api.dev.nals.vn/api';
      case Flavor.production:
        return 'https://trackforms-backend-dev.azurewebsites.net/api';
      default:
        return 'https://trackforms-backend-dev.azurewebsites.net/api';
    }
  }
  static String get appApiWebSocketBaseUrl {
    switch (EnvConstants.flavor) {
      case Flavor.develop:
        return 'wss://api.weego.in/cable/cable';
      case Flavor.qa:
        return 'https://dev-api-gateway-c7s5zzga.uc.gateway.dev/api';
      case Flavor.staging:
        return 'http://api.dev.nals.vn/api';
      case Flavor.production:
        return 'https://trackforms-backend-dev.azurewebsites.net/api';
      default:
        return 'https://trackforms-backend-dev.azurewebsites.net/api';
    }
  }
}
