import 'package:parent/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable()
class FirstTimeRouteGuard extends AutoRouteGuard with LogMixin {
  FirstTimeRouteGuard(this._isFirstTimeLaunchUseCase);

  final IsFirstTimeLaunchUseCase _isFirstTimeLaunchUseCase;

  bool get _isFirstTimeLaunch => runCatching(
          action: () => _isFirstTimeLaunchUseCase
              .execute(const IsFirstTimeLaunchInput())).when(
        success: (output) => output.isFirstLaunchApp,
        failure: (e) => false,
      );

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    logD("_isFirstTimeLaunch $_isFirstTimeLaunch");
    if (_isFirstTimeLaunch) {
      //resolver.redirect(SplashRoute());
    } else {
      resolver.next(true);
    }
  }
}
