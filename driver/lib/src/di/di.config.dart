// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domain/domain.dart' as _i494;
import 'package:domain/domain.dart';
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../app/base_bloc/common/common_bloc.dart';
import '../app/bloc/app_bloc.dart';
import '../helper/local_push_notification_helper.dart' as _i409;
import '../modules/auth/registration/registration_bloc.dart' as _i653;
import '../modules/chat/chat_bloc.dart' as _i54;
import '../modules/dashboard/dashboard_bloc.dart' as _i2;
import '../modules/home/home_bloc.dart' as _i879;
import '../modules/live_tracking/tracking_bloc.dart' as _i610;
import '../modules/profile/profile_bloc.dart' as _i1044;
import '../modules/rides/rides_bloc.dart' as _i118;
import '../modules/splash/splash_page_bloc.dart' as _i665;
import '../modules/trips/trip_summary_bloc.dart' as _i441;
import '../navigation/app_router.dart' as _i630;
import '../navigation/middleware/first_route_guard.dart' as _i398;
import '../navigation/middleware/first_route_guard.dart';
import '../navigation/middleware/route_guard.dart' as _i779;
import '../navigation/middleware/route_guard.dart';

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.factory<_i665.SplashPageBloc>(() => _i665.SplashPageBloc());
    gh.factory<_i118.RidesBloc>(() => _i118.RidesBloc());
    gh.factory<_i54.ChatBloc>(() => _i54.ChatBloc());
    gh.factory<_i653.RegistrationBloc>(() => _i653.RegistrationBloc());
    gh.factory<_i2.DashboardBloc>(() => _i2.DashboardBloc());
    gh.lazySingleton<_i409.LocalPushNotificationHelper>(
        () => _i409.LocalPushNotificationHelper());
    gh.factory<CommonBloc>(() => CommonBloc(gh<ClearCurrentUserDataUseCase>()));
    gh.lazySingleton<_i630.AppRootRouter>(() => _i630.AppRootRouter(
          routeGuard: gh<_i779.RouteGuard>(),
          firstTimeRouteGuard: gh<_i398.FirstTimeRouteGuard>(),
        ));
    gh.factory<_i879.HomeBloc>(() => _i879.HomeBloc(
          gh<_i494.GetCurrentDriverTripUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<RouteGuard>(() => RouteGuard(gh<IsLoggedInUseCase>()));
    gh.factory<_i1044.ProfileBloc>(() => _i1044.ProfileBloc(
          gh<_i494.LogoutUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i610.TrackingBloc>(() => _i610.TrackingBloc(
          gh<_i494.StartTrackingUseCase>(),
          gh<_i494.StopTrackingUseCase>(),
          gh<_i494.StartTripUseCase>(),
          gh<_i494.EndTripUseCase>(),
          gh<_i494.GetStopsUseCase>(),
          gh<_i494.GetDeviceLocationStreamUseCase>(),
          gh<_i494.GetCurrentLocationUseCase>(),
        ));
    gh.lazySingleton<AppBloc>(() => AppBloc(
          gh<GetInitialAppDataUseCase>(),
          gh<SaveIsDarkModeUseCase>(),
          gh<SaveLanguageCodeUseCase>(),
        ));
    gh.factory<FirstTimeRouteGuard>(
        () => FirstTimeRouteGuard(gh<IsFirstTimeLaunchUseCase>()));
    gh.factory<_i441.TripSummaryBloc>(() => _i441.TripSummaryBloc(
          gh<_i494.GetCurrentDriverTripUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    return this;
  }
}
