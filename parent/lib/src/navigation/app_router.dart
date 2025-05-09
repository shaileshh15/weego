import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';

import 'middleware/first_route_guard.dart';
import 'middleware/route_guard.dart';
import 'package:parent/src/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
@LazySingleton()
class AppRootRouter extends _$AppRootRouter {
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
        // AutoRoute(
        //     path: '/dashboard',
        //     initial: true,
        //     page: DashboardRoute.page,
        //     guards: [
        //       routeGuard
        //     ],
        //     children: [
        //       RedirectRoute(path: '', redirectTo: 'home'),
        //       AutoRoute(
        //         path: "home",
        //         page: HomeTab.page,
        //         children: [
        //           AutoRoute(
        //             path: "",
        //             page: HomeRoute.page,
        //           ),
        //         ],
        //       ),
        //       AutoRoute(
        //         path: "Shorts",
        //         page: HistoryTab.page,
        //         children: [
        //           AutoRoute(
        //             path: "",
        //             page: HistoryRoute.page,
        //           ),
        //         ],
        //       ),
        //       AutoRoute(
        //         path: "Favorites",
        //         page: FavoritesTab.page,
        //         children: [
        //           AutoRoute(
        //             path: "",
        //             page: FavoriteRoute.page,
        //           ),
        //         ],
        //       ),
        //       AutoRoute(
        //         path: "Messenger",
        //         page: MessengerTab.page,
        //         children: [
        //           AutoRoute(
        //             path: "",
        //             page: MessengerRoute.page,
        //           ),
        //         ],
        //       ),
        //       AutoRoute(
        //         path: "Switch",
        //         page: MessengerTab.page,
        //         children: [
        //           AutoRoute(
        //             path: "",
        //             page: MessengerRoute.page,
        //           ),
        //         ],
        //       ),
        //     ]),
        // AutoRoute(
        //   path: "/accountCreation",
        //   page: HearAboutUsRoute.page,
        //   guards: [routeGuard],
        // ),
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
        // AutoRoute(
        //   path: '/onBoarding',
        //   page: OnBoardingRoute.page,
        // ),
        // AutoRoute(
        //   path: "/profileAccountSetup",
        //   guards: [routeGuard],
        //   page: ProfileAccountSetupRoute.page,
        // ),
        // AutoRoute(
        //   path: "/previewProfilePicture",
        //   page: PreviewProfilePictureRoute.page,
        // ),
        // AutoRoute(
        //   path: "/editProfilePicturePage",
        //   page: EditProfilePictureRoute.page,
        // ),
        // AutoRoute(
        //   path: "/profileVerificationScreenRoute",
        //   page: ProfileVerificationRoute.page,
        // ),
        // AutoRoute(
        //   path: '/addPreference',
        //   guards: [routeGuard],
        //   page: SelectPreferenceRoute.page,
        // ),
        // AutoRoute(
        //   page: QuestionnaireRoute.page,
        //   guards: [routeGuard],
        //   path: "/information",
        // ),
        // AutoRoute(
        //     page: MapPreferenceRoute.page,
        //     guards: [routeGuard],
        //     path: "/map_preference"),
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
        // AutoRoute(
        //     page: ContactSupportTeamRoute.page,
        //     guards: [routeGuard],
        //     path: "/contact_support_team"),
        // AutoRoute(
        //     page: SupportChatRoute.page,
        //     guards: [routeGuard],
        //     path: "/support_chat"),
        // AutoRoute(
        //   page: PersonaVerificationRoute.page,
        //   guards: [routeGuard],
        //   path: "/personaVerification",
        // ),
        // AutoRoute(
        //   page: PersonaVerificationRoute.page,
        //   guards: [routeGuard],
        //   path: "/personaVerification",
        // ),
        // AutoRoute(
        //   path: "/Search",
        //   guards: [routeGuard],
        //   page: SearchRoute.page,
        // ),
      ];
}
