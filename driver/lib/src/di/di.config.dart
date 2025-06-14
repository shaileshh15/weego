// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domain/domain.dart';
import 'package:driver/src/modules/auth/registration/registration_bloc.dart'
    as _i120;
import 'package:driver/src/modules/chat/chat_bloc.dart' as _i408;
import 'package:driver/src/modules/rides/rides_bloc.dart' as _i1003;
import 'package:driver/src/modules/splash/splash_page_bloc.dart' as _i106;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../app/base_bloc/common/common_bloc.dart';
import '../app/bloc/app_bloc.dart';
import '../helper/local_push_notification_helper.dart';
import '../modules/dashboard/dashboard_bloc.dart';
import '../modules/home/home_bloc.dart';
import '../modules/live_tracking/tracking_bloc.dart';
import '../modules/profile/profile_bloc.dart';
import '../modules/trips/trip_summary_bloc.dart';
import '../navigation/app_router.dart';
import '../navigation/middleware/first_route_guard.dart';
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
    gh.factory<_i106.SplashPageBloc>(() => _i106.SplashPageBloc());
    gh.factory<_i1003.RidesBloc>(() => _i1003.RidesBloc());
    gh.factory<_i408.ChatBloc>(() => _i408.ChatBloc());
    gh.factory<_i120.RegistrationBloc>(() => _i120.RegistrationBloc());
    gh.factory<DashboardBloc>(() => DashboardBloc());
    gh.lazySingleton<LocalPushNotificationHelper>(
        () => LocalPushNotificationHelper());
    gh.factory<CommonBloc>(() => CommonBloc(gh<ClearCurrentUserDataUseCase>()));
    gh.factory<TripSummaryBloc>(
        () => TripSummaryBloc(gh<GetCurrentDriverTripUseCase>()));
    gh.factory<ProfileBloc>(() => ProfileBloc(gh<LogoutUseCase>()));
    gh.factory<TrackingBloc>(() => TrackingBloc(
          gh<StartTrackingUseCase>(),
          gh<StopTrackingUseCase>(),
          gh<GetLocationStreamUseCase>(),
          gh<GetRideUseCase>(),
          gh<GetStopsUseCase>(),
          gh<GetDeviceLocationStreamUseCase>(),
          gh<GetCurrentLocationUseCase>(),
        ));
    gh.factory<RouteGuard>(() => RouteGuard(gh<IsLoggedInUseCase>()));
    gh.lazySingleton<AppBloc>(() => AppBloc(
          gh<GetInitialAppDataUseCase>(),
          gh<SaveIsDarkModeUseCase>(),
          gh<SaveLanguageCodeUseCase>(),
        ));
    gh.factory<FirstTimeRouteGuard>(
        () => FirstTimeRouteGuard(gh<IsFirstTimeLaunchUseCase>()));
    gh.factory<HomeBloc>(() => HomeBloc(
          gh<GetCurrentDriverTripUseCase>(),
          gh<GetUserInfoUseCase>(),
        ));
    gh.lazySingleton<AppRootRouter>(() => AppRootRouter(
          routeGuard: gh<RouteGuard>(),
          firstTimeRouteGuard: gh<FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
