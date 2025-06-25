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

import '../app/base_bloc/common/common_bloc.dart' as _i649;
import '../app/bloc/app_bloc.dart' as _i488;
import '../helper/local_push_notification_helper.dart' as _i409;
import '../modules/absence/absence_bloc.dart' as _i114;
import '../modules/auth/registration/registration_bloc.dart' as _i653;
import '../modules/chat/chat_bloc.dart' as _i54;
import '../modules/dashboard/dashboard_bloc.dart' as _i2;
import '../modules/driver_profile/driver_profile_bloc.dart' as _i247;
import '../modules/home/home_bloc.dart' as _i879;
import '../modules/live_tracking/tracking_bloc.dart' as _i610;
import '../modules/profile/profile_bloc.dart' as _i1044;
import '../modules/rides/rides_bloc.dart' as _i118;
import '../modules/splash/splash_page_bloc.dart' as _i665;
import '../modules/student_profile/student_profile_bloc.dart' as _i226;
import '../modules/trip/trip_bloc.dart';
import '../navigation/app_router.dart' as _i630;
import '../navigation/middleware/first_route_guard.dart' as _i398;
import '../navigation/middleware/route_guard.dart' as _i779;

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
    gh.factory<_i247.DriverProfileBloc>(
        () => _i247.DriverProfileBloc(gh<_i494.GetDriverUseCase>()));
    gh.factory<_i226.StudentProfileBloc>(() => _i226.StudentProfileBloc(
          gh<_i494.SendAbsenceNotificationUseCase>(),
          gh<_i494.GetStudentUseCase>(),
        ));
    gh.factory<_i114.AbsenceBloc>(
        () => _i114.AbsenceBloc(gh<_i494.SubmitAbsenceUseCase>()));
    gh.factory<_i1044.ProfileBloc>(() => _i1044.ProfileBloc(
          gh<_i494.LogoutUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i610.TrackingBloc>(() => _i610.TrackingBloc(
          gh<_i494.StartTrackingUseCase>(),
          gh<_i494.StopTrackingUseCase>(),
          gh<_i494.GetRemoteLocationStreamUseCase>(),
          gh<_i494.GetStopsUseCase>(),
          gh<_i494.GetParentChildrenUseCase>(),
          gh<_i494.GetRideUseCase>(),
        ));
    gh.factory<_i649.CommonBloc>(
        () => _i649.CommonBloc(gh<_i494.ClearCurrentUserDataUseCase>()));
    gh.factory<_i398.FirstTimeRouteGuard>(
        () => _i398.FirstTimeRouteGuard(gh<_i494.IsFirstTimeLaunchUseCase>()));
    gh.factory<TripBloc>(() => TripBloc(
          gh<GetRideUseCase>(),
          gh<GetParentChildrenUseCase>(),
        ));
    gh.lazySingleton<_i488.AppBloc>(() => _i488.AppBloc(
          gh<_i494.GetInitialAppDataUseCase>(),
          gh<_i494.SaveIsDarkModeUseCase>(),
          gh<_i494.SaveLanguageCodeUseCase>(),
        ));
    gh.factory<_i879.HomeBloc>(() => _i879.HomeBloc(
          gh<_i494.GetParentChildrenUseCase>(),
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.GetStudentsUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i779.RouteGuard>(
        () => _i779.RouteGuard(gh<_i494.IsLoggedInUseCase>()));
    gh.lazySingleton<_i630.AppRootRouter>(() => _i630.AppRootRouter(
          routeGuard: gh<_i779.RouteGuard>(),
          firstTimeRouteGuard: gh<_i398.FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
