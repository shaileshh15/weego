// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:data/data.dart' as _i437;
import 'package:domain/domain.dart' as _i494;
import 'package:domain/domain.dart';
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../app/base_bloc/common/common_bloc.dart' as _i649;
import '../app/bloc/app_bloc.dart' as _i488;
import '../helper/local_push_notification_helper.dart' as _i409;
import '../modules/auth/registration/registration_bloc.dart' as _i653;
import '../modules/chat/chat_bloc.dart' as _i54;
import '../modules/dashboard/dashboard_bloc.dart';
import '../modules/home/home_bloc.dart' as _i879;
import '../modules/live_tracking/tracking_bloc.dart';
import '../modules/navigation/bloc/driver_navigation_bloc.dart' as _i577;
import '../modules/profile/profile_bloc.dart';
import '../modules/rides/rides_bloc.dart' as _i118;
import '../modules/splash/splash_page_bloc.dart' as _i665;
import '../modules/trips/trip_summary_bloc.dart' as _i441;
import '../navigation/app_router.dart' as _i630;
import '../navigation/middleware/first_route_guard.dart' as _i398;
import '../navigation/middleware/route_guard.dart' as _i779;
import '../services/navigation_instruction_service.dart' as _i526;
import '../services/navigation_instruction_service.dart';
import '../services/route_calculation_service.dart' as _i530;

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
    gh.factory<DashboardBloc>(() => DashboardBloc());
    gh.factory<_i526.NavigationInstructionService>(
        () => _i526.NavigationInstructionService());
    gh.lazySingleton<_i409.LocalPushNotificationHelper>(
        () => _i409.LocalPushNotificationHelper());
    gh.factory<_i879.HomeBloc>(() => _i879.HomeBloc(
          gh<_i494.GetCurrentDriverTripUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i577.DriverNavigationBloc>(() => _i577.DriverNavigationBloc(
          gh<_i494.GetRideUseCase>(),
          gh<_i494.StartNavigationUseCase>(),
          gh<_i494.StartTripUseCase>(),
          gh<_i494.EndTripUseCase>(),
          gh<_i494.GetCurrentLocationUseCase>(),
          gh<_i494.GetDeviceLocationStreamUseCase>(),
          gh<_i494.DisconnectWebSocketUseCase>(),
          gh<_i437.GoogleMapsDataSource>(),
        ));
    gh.factory<_i530.RouteCalculationService>(
        () => _i530.RouteCalculationService(gh<_i437.GoogleMapsDataSource>()));
    gh.factory<ProfileBloc>(() => ProfileBloc(
          gh<LogoutUseCase>(),
          gh<GetUserInfoUseCase>(),
        ));
    gh.factory<_i649.CommonBloc>(
        () => _i649.CommonBloc(gh<_i494.ClearCurrentUserDataUseCase>()));
    gh.factory<_i398.FirstTimeRouteGuard>(
        () => _i398.FirstTimeRouteGuard(gh<_i494.IsFirstTimeLaunchUseCase>()));
    gh.lazySingleton<_i488.AppBloc>(() => _i488.AppBloc(
          gh<_i494.GetInitialAppDataUseCase>(),
          gh<_i494.SaveIsDarkModeUseCase>(),
          gh<_i494.SaveLanguageCodeUseCase>(),
        ));
    gh.factory<_i779.RouteGuard>(
        () => _i779.RouteGuard(gh<_i494.IsLoggedInUseCase>()));
    gh.factory<TrackingBloc>(() => TrackingBloc(
          gh<StartTrackingUseCase>(),
          gh<StopTrackingUseCase>(),
          gh<StartTripUseCase>(),
          gh<EndTripUseCase>(),
          gh<GetStopsUseCase>(),
          gh<GetDeviceLocationStreamUseCase>(),
          gh<GetCurrentLocationUseCase>(),
          gh<NavigationInstructionService>(),
        ));
    gh.factory<_i441.TripSummaryBloc>(() => _i441.TripSummaryBloc(
          gh<_i494.GetCurrentDriverTripUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.lazySingleton<_i630.AppRootRouter>(() => _i630.AppRootRouter(
          routeGuard: gh<_i779.RouteGuard>(),
          firstTimeRouteGuard: gh<_i398.FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
