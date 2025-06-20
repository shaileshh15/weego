import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';

import '../modules/driver_profile/driver_profile_page.dart';
import 'middleware/first_route_guard.dart';
import 'middleware/route_guard.dart';
import 'package:parent/src/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
@LazySingleton()
class AppRootRouter extends RootStackRouter {
  AppRootRouter({required this.routeGuard, required this.firstTimeRouteGuard});

  // @override
  // RouteType get defaultRouteType =>
  //     const RouteType.material(); //.cupertino, .adaptive ..etc

  RouteGuard routeGuard; // = RouteGuard(Get.find<IsLoggedInUseCase>());
  FirstTimeRouteGuard firstTimeRouteGuard;

  @override
  List<AutoRoute> get routes => [
        RedirectRoute(path: '/', redirectTo: '/dashboard'),
        AutoRoute(
            path: '/dashboard',
            initial: true,
            page: DashboardRoute.page,
            guards: [
              routeGuard
            ],
            children: [
              RedirectRoute(path: '', redirectTo: 'home'),
              AutoRoute(
                path: "home",
                page: HomeTab.page,
                children: [
                  AutoRoute(
                    path: "",
                    page: HomeRoute.page,
                  ),
                  AutoRoute(
                    path: "liveTracking",
                    page: TrackingMapRoute.page,
                  ),
                  AutoRoute(
                    path: "tripDetails",
                    page: TripDetailsRoute.page,
                  ),
                ],
              ),
              AutoRoute(
                path: "Rides",
                page: RidesTab.page,
                children: [
                  AutoRoute(
                    path: "",
                    page: RidesRoute.page,
                  ),
                ],
              ),
              AutoRoute(
                path: "Chat",
                page: ChatTab.page,
                children: [
                  AutoRoute(
                    path: "",
                    page: ChatRoute.page,
                  ),
                ],
              ),
              AutoRoute(
                path: "Profile",
                page: ProfileTab.page,
                children: [
                  AutoRoute(
                    path: "",
                    page: ProfileRoute.page,
                  ),
                ],
              ),
            ]),
        AutoRoute(
          path: "/driverProfile",
          page: DriverProfileRoute.page,
        ),
        AutoRoute(
          path: '/student/:studentId',
          page: StudentProfileRoute.page,
        ),
        AutoRoute(
          path: '/student/:studentId/absence',
          page: AbsenceRoute.page,
        ),
        AutoRoute(
          path: '/splash',
          page: SplashRoute.page,
        ),
        AutoRoute(
          path: '/registration',
          page: RegistrationRoute.page,
        ),
        AutoRoute(
          path: '/login',
          page: AuthenticationRoute.page,
        ),
        AutoRoute(
          path: '/otpVerification',
          page: OtpVerificationRoute.page,
        ),
      ];
}
