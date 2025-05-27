// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:admin/src/app/base_bloc/common/common_bloc.dart' as _i730;
import 'package:admin/src/app/bloc/app_bloc.dart' as _i146;
import 'package:admin/src/helper/local_push_notification_helper.dart' as _i429;
import 'package:admin/src/modules/attendee/add_attendee/add_attendee_bloc.dart'
    as _i809;
import 'package:admin/src/modules/attendee/attendee_list/attendee_bloc.dart'
    as _i463;
import 'package:admin/src/modules/auth/registration/registration_bloc.dart'
    as _i906;
import 'package:admin/src/modules/common/address/address_dialog_manager.dart'
    as _i824;
import 'package:admin/src/modules/common/address/place_bloc.dart' as _i607;
import 'package:admin/src/modules/common/file_upload/file_upload_bloc.dart'
    as _i572;
import 'package:admin/src/modules/dashboard/dashboard_bloc.dart' as _i80;
import 'package:admin/src/modules/drivers/add_driver/add_driver_form_bloc.dart'
    as _i531;
import 'package:admin/src/modules/drivers/drivers_list/drivers_bloc.dart'
    as _i40;
import 'package:admin/src/modules/grade_sections/grade_list/grade_section_bloc.dart'
    as _i17;
import 'package:admin/src/modules/home/home_bloc.dart' as _i136;
import 'package:admin/src/modules/map/maps_bloc.dart' as _i631;
import 'package:admin/src/modules/rides/rides_bloc.dart' as _i907;
import 'package:admin/src/modules/rides/rides_bottom_sheet/ride_bloc.dart'
    as _i355;
import 'package:admin/src/modules/rides/stop_tab/stop_bloc.dart' as _i1019;
import 'package:admin/src/modules/routes/route_detail/route_detail_page.dart'
    as _i449;
import 'package:admin/src/modules/routes/routes_list/routes_bloc.dart' as _i69;
import 'package:admin/src/modules/splash/splash_page_bloc.dart' as _i157;
import 'package:admin/src/modules/students/add_student/add_student_form_bloc.dart'
    as _i194;
import 'package:admin/src/modules/students/parent/parent_bloc.dart' as _i33;
import 'package:admin/src/modules/students/parent/parent_bloc_repository.dart'
    as _i1009;
import 'package:admin/src/modules/students/student_details/student_details_bloc.dart'
    as _i861;
import 'package:admin/src/modules/students/student_details/tabs/routes/student_routes_bloc.dart'
    as _i207;
import 'package:admin/src/modules/students/student_list/students_bloc.dart'
    as _i291;
import 'package:admin/src/modules/vehicle/add_vehicle/add_vehicle_bloc.dart'
    as _i480;
import 'package:admin/src/modules/vehicle/vehicle_bloc.dart' as _i531;
import 'package:admin/src/navigation/app_router.dart' as _i665;
import 'package:admin/src/navigation/middleware/first_route_guard.dart'
    as _i533;
import 'package:admin/src/navigation/middleware/route_guard.dart' as _i669;
import 'package:domain/domain.dart' as _i494;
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
    gh.factory<_i136.HomeBloc>(() => _i136.HomeBloc());
    gh.factory<_i157.SplashPageBloc>(() => _i157.SplashPageBloc());
    gh.factory<_i531.AddDriverFormBloc>(() => _i531.AddDriverFormBloc());
    gh.factory<_i906.RegistrationBloc>(() => _i906.RegistrationBloc());
    gh.factory<_i1009.ParentBlocRepository>(
        () => _i1009.ParentBlocRepository());
    gh.factory<_i824.AddressDialogManager>(() => _i824.AddressDialogManager());
    gh.factory<_i631.MapsBloc>(() => _i631.MapsBloc());
    gh.lazySingleton<_i429.LocalPushNotificationHelper>(
        () => _i429.LocalPushNotificationHelper());
    gh.factory<_i809.AddAttendeeBloc>(() => _i809.AddAttendeeBloc(
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.AddAttendeeUseCase>(),
        ));
    gh.factory<_i480.AddVehicleBloc>(() => _i480.AddVehicleBloc(
          gh<_i494.AddVehicleUseCase>(),
          gh<_i494.GetDriversUseCase>(),
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.GetAttendeesUseCase>(),
        ));
    gh.factory<_i355.RideBloc>(
        () => _i355.RideBloc(gh<_i494.GetRideUseCase>()));
    gh.factory<_i291.StudentsBloc>(() => _i291.StudentsBloc(
          gh<_i494.GetStudentsUseCase>(),
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.DeleteStudentUseCase>(),
          gh<_i494.AutoAssignStudentsUseCase>(),
        ));
    gh.factory<_i531.VehicleBloc>(() => _i531.VehicleBloc(
          gh<_i494.GetVehiclesUseCase>(),
          gh<_i494.UserRoleUseCase>(),
        ));
    gh.factory<_i607.PlaceBloc>(
        () => _i607.PlaceBloc(gh<_i494.GoogleAddressUseCase>()));
    gh.factory<_i449.RouteDetailBloc>(
        () => _i449.RouteDetailBloc(gh<_i494.GetRouteUseCase>()));
    gh.factory<_i207.StudentRoutesBloc>(
        () => _i207.StudentRoutesBloc(gh<_i494.GetRouteUseCase>()));
    gh.factory<_i463.AttendeeBloc>(() => _i463.AttendeeBloc(
          gh<_i494.GetAttendeesUseCase>(),
          gh<_i494.UserRoleUseCase>(),
        ));
    gh.factory<_i17.GradeSectionBloc>(() => _i17.GradeSectionBloc(
          gh<_i494.GetGradesUseCase>(),
          gh<_i494.UserRoleUseCase>(),
        ));
    gh.factory<_i80.DashboardBloc>(
        () => _i80.DashboardBloc(gh<_i494.LogoutUseCase>()));
    gh.factory<_i907.RidesBloc>(() => _i907.RidesBloc(
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.GetRidesUseCase>(),
          gh<_i494.GetGradesUseCase>(),
        ));
    gh.factory<_i69.RoutesBloc>(() => _i69.RoutesBloc(
          gh<_i494.GetRoutesUseCase>(),
          gh<_i494.UserRoleUseCase>(),
          gh<_i494.AutoAssignStudentsUseCase>(),
        ));
    gh.factory<_i730.CommonBloc>(
        () => _i730.CommonBloc(gh<_i494.ClearCurrentUserDataUseCase>()));
    gh.factory<_i533.FirstTimeRouteGuard>(
        () => _i533.FirstTimeRouteGuard(gh<_i494.IsFirstTimeLaunchUseCase>()));
    gh.factory<_i1019.StopBloc>(
        () => _i1019.StopBloc(gh<_i494.GetStopsUseCase>()));
    gh.factory<_i33.ParentBloc>(
        () => _i33.ParentBloc(parent: gh<_i494.Parents>()));
    gh.lazySingleton<_i146.AppBloc>(() => _i146.AppBloc(
          gh<_i494.GetInitialAppDataUseCase>(),
          gh<_i494.SaveIsDarkModeUseCase>(),
          gh<_i494.SaveLanguageCodeUseCase>(),
        ));
    gh.factory<_i194.AddStudentFormBloc>(() => _i194.AddStudentFormBloc(
          gh<_i494.GetGradesUseCase>(),
          gh<_i494.AddStudentUseCase>(),
        ));
    gh.factory<_i40.DriversBloc>(() => _i40.DriversBloc(
          gh<_i494.GetDriversUseCase>(),
          gh<_i494.UserRoleUseCase>(),
        ));
    gh.factory<_i669.RouteGuard>(
        () => _i669.RouteGuard(gh<_i494.IsLoggedInUseCase>()));
    gh.factory<_i861.StudentDetailsBloc>(() => _i861.StudentDetailsBloc(
          gh<_i494.GetStudentUseCase>(),
          gh<_i494.UserRoleUseCase>(),
        ));
    gh.factory<_i572.FileUploadBloc>(() => _i572.FileUploadBloc(
          gh<_i494.FileUploadUseCase>(),
          gh<_i494.BulkUploadUseCase>(),
          gh<_i494.DownloadFileUseCase>(),
        ));
    gh.lazySingleton<_i665.AppRootRouter>(() => _i665.AppRootRouter(
          routeGuard: gh<_i669.RouteGuard>(),
          firstTimeRouteGuard: gh<_i533.FirstTimeRouteGuard>(),
        ));
    return this;
  }
}
