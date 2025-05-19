// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

abstract class _$AppRootRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRootRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    AuthenticationRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const AuthenticationPage()),
      );
    },
    ChatRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const ChatPage()),
      );
    },
    ChatTab.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ChatTabPage(),
      );
    },
    DashboardRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const DashboardPage()),
      );
    },
    HomeRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const HomePage()),
      );
    },
    HomeTab.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const HomeTabPage(),
      );
    },
    OtpVerificationRoute.name: (routeData) {
      final args = routeData.argsAs<OtpVerificationRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: OtpVerificationPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        )),
      );
    },
    ProfileRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const ProfilePage()),
      );
    },
    ProfileTab.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ProfileTabPage(),
      );
    },
    RegistrationRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const RegistrationPage()),
      );
    },
    RidesRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const RidesPage()),
      );
    },
    RidesTab.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const RidesTabPage(),
      );
    },
    SplashRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const SplashPage()),
      );
    },
    TrackingMapRoute.name: (routeData) {
      final args = routeData.argsAs<TrackingMapRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: TrackingMapPage(
          key: args.key,
          rideId: args.rideId,
          initialCameraPosition: args.initialCameraPosition,
        )),
      );
    },
    TripSummaryRoute.name: (routeData) {
      final args = routeData.argsAs<TripSummaryRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: TripSummaryPage(
          key: args.key,
          status: args.status,
        )),
      );
    },
  };
}

/// generated route for
/// [AuthenticationPage]
class AuthenticationRoute extends PageRouteInfo<void> {
  const AuthenticationRoute({List<PageRouteInfo>? children})
      : super(
          AuthenticationRoute.name,
          initialChildren: children,
        );

  static const String name = 'AuthenticationRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ChatPage]
class ChatRoute extends PageRouteInfo<void> {
  const ChatRoute({List<PageRouteInfo>? children})
      : super(
          ChatRoute.name,
          initialChildren: children,
        );

  static const String name = 'ChatRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ChatTabPage]
class ChatTab extends PageRouteInfo<void> {
  const ChatTab({List<PageRouteInfo>? children})
      : super(
          ChatTab.name,
          initialChildren: children,
        );

  static const String name = 'ChatTab';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [DashboardPage]
class DashboardRoute extends PageRouteInfo<void> {
  const DashboardRoute({List<PageRouteInfo>? children})
      : super(
          DashboardRoute.name,
          initialChildren: children,
        );

  static const String name = 'DashboardRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [HomePage]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [HomeTabPage]
class HomeTab extends PageRouteInfo<void> {
  const HomeTab({List<PageRouteInfo>? children})
      : super(
          HomeTab.name,
          initialChildren: children,
        );

  static const String name = 'HomeTab';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [OtpVerificationPage]
class OtpVerificationRoute extends PageRouteInfo<OtpVerificationRouteArgs> {
  OtpVerificationRoute({
    Key? key,
    required String phoneNumber,
    List<PageRouteInfo>? children,
  }) : super(
          OtpVerificationRoute.name,
          args: OtpVerificationRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'OtpVerificationRoute';

  static const PageInfo<OtpVerificationRouteArgs> page =
      PageInfo<OtpVerificationRouteArgs>(name);
}

class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'OtpVerificationRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [ProfilePage]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
      : super(
          ProfileRoute.name,
          initialChildren: children,
        );

  static const String name = 'ProfileRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ProfileTabPage]
class ProfileTab extends PageRouteInfo<void> {
  const ProfileTab({List<PageRouteInfo>? children})
      : super(
          ProfileTab.name,
          initialChildren: children,
        );

  static const String name = 'ProfileTab';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RegistrationPage]
class RegistrationRoute extends PageRouteInfo<void> {
  const RegistrationRoute({List<PageRouteInfo>? children})
      : super(
          RegistrationRoute.name,
          initialChildren: children,
        );

  static const String name = 'RegistrationRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RidesPage]
class RidesRoute extends PageRouteInfo<void> {
  const RidesRoute({List<PageRouteInfo>? children})
      : super(
          RidesRoute.name,
          initialChildren: children,
        );

  static const String name = 'RidesRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RidesTabPage]
class RidesTab extends PageRouteInfo<void> {
  const RidesTab({List<PageRouteInfo>? children})
      : super(
          RidesTab.name,
          initialChildren: children,
        );

  static const String name = 'RidesTab';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SplashPage]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
      : super(
          SplashRoute.name,
          initialChildren: children,
        );

  static const String name = 'SplashRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [TrackingMapPage]
class TrackingMapRoute extends PageRouteInfo<TrackingMapRouteArgs> {
  TrackingMapRoute({
    Key? key,
    required int rideId,
    CameraPosition initialCameraPosition = const CameraPosition(
        target: LatLng(37.42796133580664, -122.085749655962), zoom: 14.4746),
    List<PageRouteInfo>? children,
  }) : super(
          TrackingMapRoute.name,
          args: TrackingMapRouteArgs(
            key: key,
            rideId: rideId,
            initialCameraPosition: initialCameraPosition,
          ),
          initialChildren: children,
        );

  static const String name = 'TrackingMapRoute';

  static const PageInfo<TrackingMapRouteArgs> page =
      PageInfo<TrackingMapRouteArgs>(name);
}

class TrackingMapRouteArgs {
  const TrackingMapRouteArgs({
    this.key,
    required this.rideId,
    this.initialCameraPosition = const CameraPosition(
        target: LatLng(37.42796133580664, -122.085749655962), zoom: 14.4746),
  });

  final Key? key;

  final int rideId;

  final CameraPosition initialCameraPosition;

  @override
  String toString() {
    return 'TrackingMapRouteArgs{key: $key, rideId: $rideId, initialCameraPosition: $initialCameraPosition}';
  }
}

/// generated route for
/// [TripSummaryPage]
class TripSummaryRoute extends PageRouteInfo<TripSummaryRouteArgs> {
  TripSummaryRoute({
    Key? key,
    required Status status,
    List<PageRouteInfo>? children,
  }) : super(
          TripSummaryRoute.name,
          args: TripSummaryRouteArgs(
            key: key,
            status: status,
          ),
          initialChildren: children,
        );

  static const String name = 'TripSummaryRoute';

  static const PageInfo<TripSummaryRouteArgs> page =
      PageInfo<TripSummaryRouteArgs>(name);
}

class TripSummaryRouteArgs {
  const TripSummaryRouteArgs({
    this.key,
    required this.status,
  });

  final Key? key;

  final Status status;

  @override
  String toString() {
    return 'TripSummaryRouteArgs{key: $key, status: $status}';
  }
}
