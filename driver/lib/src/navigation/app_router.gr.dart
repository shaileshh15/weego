// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AuthenticationPage]
class AuthenticationRoute extends PageRouteInfo<void> {
  const AuthenticationRoute({List<PageRouteInfo>? children})
      : super(AuthenticationRoute.name, initialChildren: children);

  static const String name = 'AuthenticationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AuthenticationPage());
    },
  );
}

/// generated route for
/// [ChatPage]
class ChatRoute extends PageRouteInfo<void> {
  const ChatRoute({List<PageRouteInfo>? children})
      : super(ChatRoute.name, initialChildren: children);

  static const String name = 'ChatRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ChatPage());
    },
  );
}

/// generated route for
/// [ChatTabPage]
class ChatTab extends PageRouteInfo<void> {
  const ChatTab({List<PageRouteInfo>? children})
      : super(ChatTab.name, initialChildren: children);

  static const String name = 'ChatTab';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ChatTabPage();
    },
  );
}

/// generated route for
/// [DashboardPage]
class DashboardRoute extends PageRouteInfo<void> {
  const DashboardRoute({List<PageRouteInfo>? children})
      : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const DashboardPage());
    },
  );
}

/// generated route for
/// [DriverNavigation1Page]
class DriverNavigation1Route extends PageRouteInfo<DriverNavigation1RouteArgs> {
  DriverNavigation1Route({
    Key? key,
    required int tripId,
    List<PageRouteInfo>? children,
  }) : super(
          DriverNavigation1Route.name,
          args: DriverNavigation1RouteArgs(key: key, tripId: tripId),
          initialChildren: children,
        );

  static const String name = 'DriverNavigation1Route';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DriverNavigation1RouteArgs>();
      return DriverNavigation1Page(key: args.key, tripId: args.tripId);
    },
  );
}

class DriverNavigation1RouteArgs {
  const DriverNavigation1RouteArgs({this.key, required this.tripId});

  final Key? key;

  final int tripId;

  @override
  String toString() {
    return 'DriverNavigation1RouteArgs{key: $key, tripId: $tripId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DriverNavigation1RouteArgs) return false;
    return key == other.key && tripId == other.tripId;
  }

  @override
  int get hashCode => key.hashCode ^ tripId.hashCode;
}

/// generated route for
/// [DriverNavigationPage]
class DriverNavigationRoute extends PageRouteInfo<DriverNavigationRouteArgs> {
  DriverNavigationRoute({
    Key? key,
    required int tripId,
    List<PageRouteInfo>? children,
  }) : super(
          DriverNavigationRoute.name,
          args: DriverNavigationRouteArgs(key: key, tripId: tripId),
          initialChildren: children,
        );

  static const String name = 'DriverNavigationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DriverNavigationRouteArgs>();
      return DriverNavigationPage(key: args.key, tripId: args.tripId);
    },
  );
}

class DriverNavigationRouteArgs {
  const DriverNavigationRouteArgs({this.key, required this.tripId});

  final Key? key;

  final int tripId;

  @override
  String toString() {
    return 'DriverNavigationRouteArgs{key: $key, tripId: $tripId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DriverNavigationRouteArgs) return false;
    return key == other.key && tripId == other.tripId;
  }

  @override
  int get hashCode => key.hashCode ^ tripId.hashCode;
}

/// generated route for
/// [GoogleMapsTestPage]
class GoogleMapsTestRoute extends PageRouteInfo<void> {
  const GoogleMapsTestRoute({List<PageRouteInfo>? children})
      : super(GoogleMapsTestRoute.name, initialChildren: children);

  static const String name = 'GoogleMapsTestRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GoogleMapsTestPage();
    },
  );
}

/// generated route for
/// [HomePage]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
      : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const HomePage());
    },
  );
}

/// generated route for
/// [HomeTabPage]
class HomeTab extends PageRouteInfo<void> {
  const HomeTab({List<PageRouteInfo>? children})
      : super(HomeTab.name, initialChildren: children);

  static const String name = 'HomeTab';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeTabPage();
    },
  );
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
          args: OtpVerificationRouteArgs(key: key, phoneNumber: phoneNumber),
          initialChildren: children,
        );

  static const String name = 'OtpVerificationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OtpVerificationRouteArgs>();
      return WrappedRoute(
        child: OtpVerificationPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
  );
}

class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({this.key, required this.phoneNumber});

  final Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'OtpVerificationRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OtpVerificationRouteArgs) return false;
    return key == other.key && phoneNumber == other.phoneNumber;
  }

  @override
  int get hashCode => key.hashCode ^ phoneNumber.hashCode;
}

/// generated route for
/// [ProfilePage]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
      : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ProfilePage());
    },
  );
}

/// generated route for
/// [ProfileTabPage]
class ProfileTab extends PageRouteInfo<void> {
  const ProfileTab({List<PageRouteInfo>? children})
      : super(ProfileTab.name, initialChildren: children);

  static const String name = 'ProfileTab';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileTabPage();
    },
  );
}

/// generated route for
/// [ProgressiveNavigationPage]
class ProgressiveNavigationRoute
    extends PageRouteInfo<ProgressiveNavigationRouteArgs> {
  ProgressiveNavigationRoute({
    Key? key,
    required int tripId,
    List<PageRouteInfo>? children,
  }) : super(
          ProgressiveNavigationRoute.name,
          args: ProgressiveNavigationRouteArgs(key: key, tripId: tripId),
          initialChildren: children,
        );

  static const String name = 'ProgressiveNavigationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProgressiveNavigationRouteArgs>();
      return ProgressiveNavigationPage(key: args.key, tripId: args.tripId);
    },
  );
}

class ProgressiveNavigationRouteArgs {
  const ProgressiveNavigationRouteArgs({this.key, required this.tripId});

  final Key? key;

  final int tripId;

  @override
  String toString() {
    return 'ProgressiveNavigationRouteArgs{key: $key, tripId: $tripId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProgressiveNavigationRouteArgs) return false;
    return key == other.key && tripId == other.tripId;
  }

  @override
  int get hashCode => key.hashCode ^ tripId.hashCode;
}

/// generated route for
/// [RegistrationPage]
class RegistrationRoute extends PageRouteInfo<void> {
  const RegistrationRoute({List<PageRouteInfo>? children})
      : super(RegistrationRoute.name, initialChildren: children);

  static const String name = 'RegistrationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const RegistrationPage());
    },
  );
}

/// generated route for
/// [RidesPage]
class RidesRoute extends PageRouteInfo<void> {
  const RidesRoute({List<PageRouteInfo>? children})
      : super(RidesRoute.name, initialChildren: children);

  static const String name = 'RidesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const RidesPage());
    },
  );
}

/// generated route for
/// [RidesTabPage]
class RidesTab extends PageRouteInfo<void> {
  const RidesTab({List<PageRouteInfo>? children})
      : super(RidesTab.name, initialChildren: children);

  static const String name = 'RidesTab';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RidesTabPage();
    },
  );
}

/// generated route for
/// [SplashPage]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
      : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SplashPage());
    },
  );
}

/// generated route for
/// [TrackingMapPage]
class TrackingMapRoute extends PageRouteInfo<TrackingMapRouteArgs> {
  TrackingMapRoute({
    Key? key,
    required int tripId,
    required String tripStatus,
    List<PageRouteInfo>? children,
  }) : super(
          TrackingMapRoute.name,
          args: TrackingMapRouteArgs(
            key: key,
            tripId: tripId,
            tripStatus: tripStatus,
          ),
          initialChildren: children,
        );

  static const String name = 'TrackingMapRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TrackingMapRouteArgs>();
      return WrappedRoute(
        child: TrackingMapPage(
          key: args.key,
          tripId: args.tripId,
          tripStatus: args.tripStatus,
        ),
      );
    },
  );
}

class TrackingMapRouteArgs {
  const TrackingMapRouteArgs({
    this.key,
    required this.tripId,
    required this.tripStatus,
  });

  final Key? key;

  final int tripId;

  final String tripStatus;

  @override
  String toString() {
    return 'TrackingMapRouteArgs{key: $key, tripId: $tripId, tripStatus: $tripStatus}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TrackingMapRouteArgs) return false;
    return key == other.key &&
        tripId == other.tripId &&
        tripStatus == other.tripStatus;
  }

  @override
  int get hashCode => key.hashCode ^ tripId.hashCode ^ tripStatus.hashCode;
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
          args: TripSummaryRouteArgs(key: key, status: status),
          initialChildren: children,
        );

  static const String name = 'TripSummaryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TripSummaryRouteArgs>();
      return WrappedRoute(
        child: TripSummaryPage(key: args.key, status: args.status),
      );
    },
  );
}

class TripSummaryRouteArgs {
  const TripSummaryRouteArgs({this.key, required this.status});

  final Key? key;

  final Status status;

  @override
  String toString() {
    return 'TripSummaryRouteArgs{key: $key, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TripSummaryRouteArgs) return false;
    return key == other.key && status == other.status;
  }

  @override
  int get hashCode => key.hashCode ^ status.hashCode;
}
