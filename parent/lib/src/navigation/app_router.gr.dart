// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AbsencePage]
class AbsenceRoute extends PageRouteInfo<AbsenceRouteArgs> {
  AbsenceRoute({
    Key? key,
    required int studentId,
    List<PageRouteInfo>? children,
  }) : super(
          AbsenceRoute.name,
          args: AbsenceRouteArgs(key: key, studentId: studentId),
          rawPathParams: {'studentId': studentId},
          initialChildren: children,
        );

  static const String name = 'AbsenceRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AbsenceRouteArgs>(
        orElse: () =>
            AbsenceRouteArgs(studentId: pathParams.getInt('studentId')),
      );
      return WrappedRoute(
        child: AbsencePage(key: args.key, studentId: args.studentId),
      );
    },
  );
}

class AbsenceRouteArgs {
  const AbsenceRouteArgs({this.key, required this.studentId});

  final Key? key;

  final int studentId;

  @override
  String toString() {
    return 'AbsenceRouteArgs{key: $key, studentId: $studentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AbsenceRouteArgs) return false;
    return key == other.key && studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode;
}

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
/// [DriverProfilePage]
class DriverProfileRoute extends PageRouteInfo<DriverProfileRouteArgs> {
  DriverProfileRoute({
    Key? key,
    required int driverId,
    List<PageRouteInfo>? children,
  }) : super(
          DriverProfileRoute.name,
          args: DriverProfileRouteArgs(key: key, driverId: driverId),
          initialChildren: children,
        );

  static const String name = 'DriverProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DriverProfileRouteArgs>();
      return WrappedRoute(
        child: DriverProfilePage(key: args.key, driverId: args.driverId),
      );
    },
  );
}

class DriverProfileRouteArgs {
  const DriverProfileRouteArgs({this.key, required this.driverId});

  final Key? key;

  final int driverId;

  @override
  String toString() {
    return 'DriverProfileRouteArgs{key: $key, driverId: $driverId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DriverProfileRouteArgs) return false;
    return key == other.key && driverId == other.driverId;
  }

  @override
  int get hashCode => key.hashCode ^ driverId.hashCode;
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

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StudentProfileRouteArgs>();
      return WrappedRoute(
        child: StudentProfilePage(
          key: args.key,
          studentId: args.studentId,
          student: args.student,
        ),
      );
    },
  );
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! StudentProfileRouteArgs) return false;
    return key == other.key &&
        studentId == other.studentId &&
        student == other.student;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode ^ student.hashCode;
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

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TrackingMapRouteArgs>();
      return WrappedRoute(
        child: TrackingMapPage(
          key: args.key,
          tripId: args.tripId,
          studentId: args.studentId,
        ),
      );
    },
  );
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TrackingMapRouteArgs) return false;
    return key == other.key &&
        tripId == other.tripId &&
        studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ tripId.hashCode ^ studentId.hashCode;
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
          args: TripDetailsRouteArgs(key: key, studentId: studentId),
          initialChildren: children,
        );

  static const String name = 'TripDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TripDetailsRouteArgs>();
      return WrappedRoute(
        child: TripDetailsPage(key: args.key, studentId: args.studentId),
      );
    },
  );
}

class TripDetailsRouteArgs {
  const TripDetailsRouteArgs({this.key, required this.studentId});

  final Key? key;

  final int studentId;

  @override
  String toString() {
    return 'TripDetailsRouteArgs{key: $key, studentId: $studentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TripDetailsRouteArgs) return false;
    return key == other.key && studentId == other.studentId;
  }

  @override
  int get hashCode => key.hashCode ^ studentId.hashCode;
}
