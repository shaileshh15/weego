// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domain/domain.dart';
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../app/base_bloc/common/common_bloc.dart';
import '../app/bloc/app_bloc.dart';
import '../helper/local_push_notification_helper.dart';
import '../modules/absence/absence_bloc.dart';
import '../modules/auth/registration/registration_bloc.dart' as _i653;
import '../modules/chat/chat_bloc.dart' as _i54;
import '../modules/dashboard/dashboard_bloc.dart' as _i2;
import '../modules/home/home_bloc.dart';
import '../modules/live_tracking/tracking_bloc.dart';
import '../modules/profile/profile_bloc.dart';
import '../modules/rides/rides_bloc.dart' as _i118;
import '../modules/splash/splash_page_bloc.dart' as _i665;
import '../modules/student_profile/student_profile_bloc.dart';
import '../modules/trip/trip_bloc.dart';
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
    gh.factory<_i665.SplashPageBloc>(() => _i665.SplashPageBloc());
    gh.factory<_i118.RidesBloc>(() => _i118.RidesBloc());
    gh.factory<_i54.ChatBloc>(() => _i54.ChatBloc());
    gh.factory<_i653.RegistrationBloc>(() => _i653.RegistrationBloc());
    gh.factory<_i2.DashboardBloc>(() => _i2.DashboardBloc());
    gh.lazySingleton<LocalPushNotificationHelper>(
        () => LocalPushNotificationHelper());
    gh.factory<TrackingBloc>(() => TrackingBloc(
          gh<StartTrackingUseCase>(),
          gh<StopTrackingUseCase>(),
          gh<GetRemoteLocationStreamUseCase>(),
          gh<GetStopsUseCase>(),
          gh<GetParentChildrenUseCase>(),
          gh<GetRideUseCase>(),
        ));
    gh.factory<CommonBloc>(() => CommonBloc(gh<ClearCurrentUserDataUseCase>()));
    gh.factory<ProfileBloc>(() => ProfileBloc(gh<LogoutUseCase>()));
    gh.factory<RouteGuard>(() => RouteGuard(gh<IsLoggedInUseCase>()));
    gh.factory<AbsenceBloc>(() => AbsenceBloc(gh<SubmitAbsenceUseCase>()));
    gh.factory<StudentProfileBloc>(() => StudentProfileBloc(
          gh<SendAbsenceNotificationUseCase>(),
          gh<GetStudentUseCase>(),
        ));
    gh.factory<TripBloc>(() => TripBloc(
          gh<GetRideUseCase>(),
          gh<GetParentChildrenUseCase>(),
        ));
    gh.factory<HomeBloc>(() => HomeBloc(
          gh<GetParentChildrenUseCase>(),
          gh<UserRoleUseCase>(),
          gh<GetStudentsUseCase>(),
          gh<GetUserInfoUseCase>(),
        ));
    gh.lazySingleton<AppBloc>(() => AppBloc(
          gh<GetInitialAppDataUseCase>(),
          gh<SaveIsDarkModeUseCase>(),
          gh<SaveLanguageCodeUseCase>(),
        ));
    gh.factory<FirstTimeRouteGuard>(
        () => FirstTimeRouteGuard(gh<IsFirstTimeLaunchUseCase>()));
    gh.lazySingleton<AppRootRouter>(() => AppRootRouter(
          routeGuard: gh<RouteGuard>(),
          firstTimeRouteGuard: gh<FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
