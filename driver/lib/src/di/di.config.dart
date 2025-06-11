// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domain/domain.dart' as _i494;
import 'package:driver/src/app/base_bloc/common/common_bloc.dart' as _i948;
import 'package:driver/src/app/bloc/app_bloc.dart' as _i1057;
import 'package:driver/src/helper/local_push_notification_helper.dart' as _i894;
import 'package:driver/src/modules/auth/registration/registration_bloc.dart'
    as _i120;
import 'package:driver/src/modules/chat/chat_bloc.dart' as _i408;
import 'package:driver/src/modules/dashboard/dashboard_bloc.dart' as _i360;
import 'package:driver/src/modules/home/home_bloc.dart' as _i336;
import 'package:driver/src/modules/live_tracking/tracking_bloc.dart' as _i5;
import 'package:driver/src/modules/profile/profile_bloc.dart' as _i501;
import 'package:driver/src/modules/rides/rides_bloc.dart' as _i1003;
import 'package:driver/src/modules/splash/splash_page_bloc.dart' as _i106;
import 'package:driver/src/modules/trips/trip_summary_bloc.dart' as _i380;
import 'package:driver/src/navigation/app_router.dart' as _i758;
import 'package:driver/src/navigation/middleware/first_route_guard.dart'
    as _i203;
import 'package:driver/src/navigation/middleware/route_guard.dart' as _i156;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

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
    gh.factory<_i106.SplashPageBloc>(() => _i106.SplashPageBloc());
    gh.factory<_i1003.RidesBloc>(() => _i1003.RidesBloc());
    gh.factory<_i408.ChatBloc>(() => _i408.ChatBloc());
    gh.factory<_i120.RegistrationBloc>(() => _i120.RegistrationBloc());
    gh.factory<_i360.DashboardBloc>(() => _i360.DashboardBloc());
    gh.lazySingleton<_i894.LocalPushNotificationHelper>(
        () => _i894.LocalPushNotificationHelper());
    gh.factory<_i336.HomeBloc>(() => _i336.HomeBloc(
          gh<_i494.GetCurrentDriverTripUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i380.TripSummaryBloc>(
        () => _i380.TripSummaryBloc(gh<_i494.GetCurrentDriverTripUseCase>()));
    gh.factory<_i501.ProfileBloc>(
        () => _i501.ProfileBloc(gh<_i494.LogoutUseCase>()));
    gh.factory<_i948.CommonBloc>(
        () => _i948.CommonBloc(gh<_i494.ClearCurrentUserDataUseCase>()));
    gh.factory<_i203.FirstTimeRouteGuard>(
        () => _i203.FirstTimeRouteGuard(gh<_i494.IsFirstTimeLaunchUseCase>()));
    gh.lazySingleton<_i1057.AppBloc>(() => _i1057.AppBloc(
          gh<_i494.GetInitialAppDataUseCase>(),
          gh<_i494.SaveIsDarkModeUseCase>(),
          gh<_i494.SaveLanguageCodeUseCase>(),
        ));
    gh.factory<_i5.TrackingBloc>(() => _i5.TrackingBloc(
          gh<_i494.StartTrackingUseCase>(),
          gh<_i494.StopTrackingUseCase>(),
          gh<_i494.GetLocationStreamUseCase>(),
          gh<_i494.GetRideUseCase>(),
          gh<_i494.GetStopsUseCase>(),
          gh<_i494.GetDeviceLocationStreamUseCase>(),
          gh<_i494.GetCurrentLocationUseCase>(),
        ));
    gh.factory<_i156.RouteGuard>(
        () => _i156.RouteGuard(gh<_i494.IsLoggedInUseCase>()));
    gh.lazySingleton<_i758.AppRootRouter>(() => _i758.AppRootRouter(
          routeGuard: gh<_i156.RouteGuard>(),
          firstTimeRouteGuard: gh<_i203.FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
