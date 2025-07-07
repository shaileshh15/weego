import 'package:admin/src/modules/dashboard/dummy.dart';
import 'package:admin/src/modules/rides/rides_wrapper.dart';
import 'package:admin/src/modules/vehicle_tracking/vehicle_tracking_wrapper.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import 'middleware/first_route_guard.dart';
import 'middleware/route_guard.dart';
import 'package:admin/src/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

part 'app_router.gr.dart';

@LazySingleton()
@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRootRouter extends RootStackRouter {
  AppRootRouter({
    required this.routeGuard,
    required this.firstTimeRouteGuard,
    required this.isLoggedInUseCase,
  });

  final IsLoggedInUseCase isLoggedInUseCase;

  String get _jwtToken {
    return isLoggedInUseCase.execute(const IsLoggedInInput()).token;
  }

  RouteGuard routeGuard;
  FirstTimeRouteGuard firstTimeRouteGuard;

  @override
  RouteType get defaultRouteType => RouteType.material();

  @override
  List<AutoRoute> get routes => [
        // RedirectRoute(path: '/', redirectTo: '/'),
        AutoRoute(path: '/', page: DashboardRoute.page, initial: true, guards: [
          routeGuard
        ], children: [
          //RedirectRoute(path: '', redirectTo: 'home'),
          AutoRoute(path: 'home', page: HomeWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: HomeRoute.page,
            ),
          ]),
          AutoRoute(
              path: 'vehicleTracking',
              page: VehicleTrackingWrapperRoute.page,
              children: [
                AutoRoute(
                  path: '',
                  page: VehicleTrackingRoute.page,
                ),
                AutoRoute(
                  path: 'routesDetails',
                  page: RideDetailRoute.page,
                ),
              ]),
          AutoRoute(path: 'routes', page: RoutesWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: RoutesRoute.page,
            ),
            AutoRoute(
              path: 'routesDetails',
              page: RouteDetailRoute.page,
            ),
          ]),
          AutoRoute(path: 'drivers', page: DriversWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: DriversRoute.page,
            ),
            AutoRoute(
              path: 'addDriver',
              page: AddDriverRoute.page,
            ),
          ]),

          AutoRoute(
              path: 'students',
              page: StudentWrapperRoute.page,
              children: [
                AutoRoute(
                  path: '',
                  page: StudentsRoute.page,
                  initial: true,
                ),
                AutoRoute(
                  path: 'addStudent',
                  page: AddStudentFormRoute.page,
                ),
              ]),
          AutoRoute(path: 'vehicle', page: VehicleWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: VehicleRoute.page,
            ),
            AutoRoute(
              path: 'addVehicle',
              page: AddVehicleRoute.page,
            ),
          ]),
          AutoRoute(
              path: 'grade_sections',
              page: GradeSectionsWrapperRoute.page,
              children: [
                AutoRoute(
                  path: '',
                  page: GradeSectionsRoute.page,
                ),
              ]),
          AutoRoute(
              path: 'attendee',
              page: AttendeeWrapperRoute.page,
              children: [
                AutoRoute(
                  path: '',
                  page: AttendeeRoute.page,
                ),
                AutoRoute(
                  path: 'addAttendee',
                  page: AddAttendeeRoute.page,
                ),
              ]),
          AutoRoute(path: 'reports', page: ReportsWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: ReportsRoute.page,
            ),
          ]),
          AutoRoute(
              path: 'configuration',
              page: ConfigurationWrapperRoute.page,
              children: [
                AutoRoute(
                  path: '',
                  page: ConfigurationRoute.page,
                ),
              ]),
          AutoRoute(path: 'qa', page: QAWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: QARoute.page,
            ),
          ]),
          AutoRoute(path: 'support', page: SupportWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: SupportRoute.page,
            ),
          ]),
          AutoRoute(path: 'Rides', page: RidesWrapperRoute.page, children: [
            AutoRoute(
              path: '',
              page: RidesRoute.page,
            ),
            AutoRoute(
              path: 'routesDetails',
              page: RideDetailRoute.page,
            ),
          ]),
        ]),

        AutoRoute(
          path: '/splash',
          page: SplashRoute.page,
        ),
        AutoRoute(
          path: '/registration',
          page: RegistrationRoute.page,
        ),
        AutoRoute(
          // initial: true,
          path: '/authentication',
          page: AuthenticationRoute.page,
        ),
        // CustomRoute(
        //   page: ImagePickerPopupRoute.page,
        //   customRouteBuilder:
        //       <T>(BuildContext context, Widget child, AutoRoutePage<T> page) {
        //     return DialogRoute(
        //         context: context,
        //         settings: page,
        //         builder: (context) {
        //           return child;
        //         });
        //   },
        // ),
      ];
}
