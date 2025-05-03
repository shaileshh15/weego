import 'package:admin/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared/shared.dart';

@Injectable()
class RouteGuard extends AutoRouteGuard with LogMixin {
  RouteGuard(this._isLoggedInUseCase);

  final IsLoggedInUseCase _isLoggedInUseCase;

  String get _jwtToken => runCatching(
              action: () => _isLoggedInUseCase.execute(const IsLoggedInInput()))
          .when(
        success: (output) => output.token,
        failure: (e) => "",
      );

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    logD("RouteGuard onNavigation");
    try {
      if (_jwtToken.isNotEmpty) {
        if (JwtDecoder.isExpired(_jwtToken)) {
          resolver.redirect(AuthenticationRoute());
        } else {
          resolver.next(true);
        }
      } else {
        resolver.redirect(AuthenticationRoute());
      }
    } catch (e) {
      resolver.redirect(AddStudentFormRoute());
    }
  }
}
