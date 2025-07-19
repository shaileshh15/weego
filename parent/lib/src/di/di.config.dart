// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domain/domain.dart' as _i494;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:parent/src/app/base_bloc/common/common_bloc.dart' as _i861;
import 'package:parent/src/app/bloc/app_bloc.dart' as _i130;
import 'package:parent/src/helper/local_push_notification_helper.dart' as _i824;
import 'package:parent/src/modules/absence/absence_bloc.dart' as _i707;
import 'package:parent/src/modules/auth/registration/registration_bloc.dart'
    as _i357;
import 'package:parent/src/modules/chat/chat_bloc.dart' as _i752;
import 'package:parent/src/modules/dashboard/dashboard_bloc.dart' as _i26;
import 'package:parent/src/modules/driver_profile/driver_profile_bloc.dart'
    as _i846;
import 'package:parent/src/modules/home/home_bloc.dart' as _i240;
import 'package:parent/src/modules/live_tracking/tracking_bloc.dart' as _i793;
import 'package:parent/src/modules/profile/profile_bloc.dart' as _i648;
import 'package:parent/src/modules/rides/rides_bloc.dart' as _i423;
import 'package:parent/src/modules/splash/splash_page_bloc.dart' as _i24;
import 'package:parent/src/modules/student_profile/student_profile_bloc.dart'
    as _i92;
import 'package:parent/src/modules/trip/trip_bloc.dart' as _i297;
import 'package:parent/src/navigation/app_router.dart' as _i766;
import 'package:parent/src/navigation/middleware/first_route_guard.dart'
    as _i721;
import 'package:parent/src/navigation/middleware/route_guard.dart' as _i288;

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
    gh.factory<_i24.SplashPageBloc>(() => _i24.SplashPageBloc());
    gh.factory<_i423.RidesBloc>(() => _i423.RidesBloc());
    gh.factory<_i752.ChatBloc>(() => _i752.ChatBloc());
    gh.factory<_i357.RegistrationBloc>(() => _i357.RegistrationBloc());
    gh.factory<_i26.DashboardBloc>(() => _i26.DashboardBloc());
    gh.lazySingleton<_i824.LocalPushNotificationHelper>(
        () => _i824.LocalPushNotificationHelper());
    gh.factory<_i846.DriverProfileBloc>(
        () => _i846.DriverProfileBloc(gh<_i494.GetDriverUseCase>()));
    gh.factory<_i92.StudentProfileBloc>(() => _i92.StudentProfileBloc(
          gh<_i494.SendAbsenceNotificationUseCase>(),
          gh<_i494.GetStudentUseCase>(),
        ));
    gh.factory<_i707.AbsenceBloc>(
        () => _i707.AbsenceBloc(gh<_i494.SubmitAbsenceUseCase>()));
    gh.factory<_i297.TripBloc>(() => _i297.TripBloc(
          gh<_i494.GetRideUseCase>(),
          gh<_i494.GetParentChildrenUseCase>(),
        ));
    gh.factory<_i648.ProfileBloc>(() => _i648.ProfileBloc(
          gh<_i494.LogoutUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i793.TrackingBloc>(() => _i793.TrackingBloc(
          gh<_i494.StartTrackingUseCase>(),
          gh<_i494.StopTrackingUseCase>(),
          gh<_i494.GetRemoteLocationStreamUseCase>(),
          gh<_i494.GetStopsUseCase>(),
          gh<_i494.GetParentChildrenUseCase>(),
          gh<_i494.GetRideUseCase>(),
        ));
    gh.factory<_i861.CommonBloc>(
        () => _i861.CommonBloc(gh<_i494.ClearCurrentUserDataUseCase>()));
    gh.factory<_i721.FirstTimeRouteGuard>(
        () => _i721.FirstTimeRouteGuard(gh<_i494.IsFirstTimeLaunchUseCase>()));
    gh.lazySingleton<_i130.AppBloc>(() => _i130.AppBloc(
          gh<_i494.GetInitialAppDataUseCase>(),
          gh<_i494.SaveIsDarkModeUseCase>(),
          gh<_i494.SaveLanguageCodeUseCase>(),
        ));
    gh.factory<_i240.HomeBloc>(() => _i240.HomeBloc(
          gh<_i494.GetParentChildrenUseCase>(),
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.GetStudentsUseCase>(),
          gh<_i494.GetUserInfoUseCase>(),
        ));
    gh.factory<_i288.RouteGuard>(
        () => _i288.RouteGuard(gh<_i494.IsLoggedInUseCase>()));
    gh.lazySingleton<_i766.AppRootRouter>(() => _i766.AppRootRouter(
          routeGuard: gh<_i288.RouteGuard>(),
          firstTimeRouteGuard: gh<_i721.FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
