//import 'package:data/src/repository/source/firebase/firebase_service.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import '../../preference/app_preferences.dart';
import 'base_interceptor.dart';

@Injectable()
class AccessTokenInterceptor extends BaseInterceptor {
  AccessTokenInterceptor(
    this._appPreferences,
  ); // this._firebaseService

  //final FirebaseService _firebaseService;
  final AppPreferences _appPreferences;

  @override
  int get priority => BaseInterceptor.accessTokenPriority;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _appPreferences.accessToken;
    if (token.isNotEmpty) {
      options.headers[ServerRequestResponseConstants.basicAuthorization] = token;
    }

    handler.next(options);
  }
}
