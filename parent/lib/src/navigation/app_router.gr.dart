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
    AbsenceRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<AbsenceRouteArgs>(
          orElse: () =>
              AbsenceRouteArgs(studentId: pathParams.getInt('studentId')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: AbsencePage(
          key: args.key,
          studentId: args.studentId,
        )),
      );
    },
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
    StudentProfileRoute.name: (routeData) {
      final args = routeData.argsAs<StudentProfileRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: StudentProfilePage(
          key: args.key,
          studentId: args.studentId,
          student: args.student,
        )),
      );
    },
    TrackingMapRoute.name: (routeData) {
      final args = routeData.argsAs<TrackingMapRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: TrackingMapPage(
          key: args.key,
          tripId: args.tripId,
          studentId: args.studentId,
        )),
      );
    },
    TripDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<TripDetailsRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(
            child: TripDetailsPage(
          key: args.key,
          studentId: args.studentId,
        )),
      );
    },
  };
}

/// generated route for
/// [AbsencePage]
class AbsenceRoute extends PageRouteInfo<AbsenceRouteArgs> {
  AbsenceRoute({
    Key? key,
    required int studentId,
    List<PageRouteInfo>? children,
  }) : super(
          AbsenceRoute.name,
          args: AbsenceRouteArgs(
            key: key,
            studentId: studentId,
          ),
          rawPathParams: {'studentId': studentId},
          initialChildren: children,
        );

  static const String name = 'AbsenceRoute';

  static const PageInfo<AbsenceRouteArgs> page =
      PageInfo<AbsenceRouteArgs>(name);
}

class AbsenceRouteArgs {
  const AbsenceRouteArgs({
    this.key,
    required this.studentId,
  });

  final Key? key;

  final int studentId;

  @override
  String toString() {
    return 'AbsenceRouteArgs{key: $key, studentId: $studentId}';
  }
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
/// [StudentProfilePage]
class StudentProfileRoute extends PageRouteInfo<StudentProfileRouteArgs> {
  StudentProfileRoute({
    Key? key,
    required int studentId,
    required StudentInfo student,
    List<PageRouteInfo>? children,
  }) : super(
          StudentProfileRoute.name,
          args: StudentProfileRouteArgs(
            key: key,
            studentId: studentId,
            student: student,
          ),
          rawPathParams: {'studentId': studentId},
          initialChildren: children,
        );

  static const String name = 'StudentProfileRoute';

  static const PageInfo<StudentProfileRouteArgs> page =
      PageInfo<StudentProfileRouteArgs>(name);
}

class StudentProfileRouteArgs {
  const StudentProfileRouteArgs({
    this.key,
    required this.studentId,
    required this.student,
  });

  final Key? key;

  final int studentId;

  final StudentInfo student;

  @override
  String toString() {
    return 'StudentProfileRouteArgs{key: $key, studentId: $studentId, student: $student}';
  }
}

/// generated route for
/// [TrackingMapPage]
class TrackingMapRoute extends PageRouteInfo<TrackingMapRouteArgs> {
  TrackingMapRoute({
    Key? key,
    required int tripId,
    required int studentId,
    List<PageRouteInfo>? children,
  }) : super(
          TrackingMapRoute.name,
          args: TrackingMapRouteArgs(
            key: key,
            tripId: tripId,
            studentId: studentId,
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
    required this.tripId,
    required this.studentId,
  });

  final Key? key;

  final int tripId;

  final int studentId;

  @override
  String toString() {
    return 'TrackingMapRouteArgs{key: $key, tripId: $tripId, studentId: $studentId}';
  }
}

/// generated route for
/// [TripDetailsPage]
class TripDetailsRoute extends PageRouteInfo<TripDetailsRouteArgs> {
  TripDetailsRoute({
    Key? key,
    required int studentId,
    List<PageRouteInfo>? children,
  }) : super(
          TripDetailsRoute.name,
          args: TripDetailsRouteArgs(
            key: key,
            studentId: studentId,
          ),
          initialChildren: children,
        );

  static const String name = 'TripDetailsRoute';

  static const PageInfo<TripDetailsRouteArgs> page =
      PageInfo<TripDetailsRouteArgs>(name);
}

class TripDetailsRouteArgs {
  const TripDetailsRouteArgs({
    this.key,
    required this.studentId,
  });

  final Key? key;

  final int studentId;

  @override
  String toString() {
    return 'TripDetailsRouteArgs{key: $key, studentId: $studentId}';
  }
}
