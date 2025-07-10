import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

//import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

enum AppRoute {
  login,
  dashboard,
  welcome,
}

enum SignUpStep {
  done,
  confirmSignUp,
}

enum SignInStep { done, confirmSignIn }

enum Gender {
  male(ServerRequestResponseConstants.male),
  female(ServerRequestResponseConstants.female),
  other(ServerRequestResponseConstants.other),
  unknown(ServerRequestResponseConstants.unknown),
  empty(ServerRequestResponseConstants.empty);

  const Gender(this.serverValue);

  final String serverValue;
}

enum LanguageCode {
  en(
      localeCode: LocaleConstants.en,
      serverValue: ServerRequestResponseConstants.en),
  es(
      localeCode: LocaleConstants.es,
      serverValue: ServerRequestResponseConstants.es);

  const LanguageCode({
    required this.localeCode,
    required this.serverValue,
  });

  final String localeCode;
  final String serverValue;

  static LanguageCode get defaultValue => en;
}

enum NotificationType {
  unknown,
  newPost,
  liked,
}

// Navigation enums
enum NavigationManeuver {
  turnLeft,
  turnRight,
  goStraight,
  uTurn,
  merge,
  exit,
  continue_,
  arrive,
  roundabout,
  fork,
  keepLeft,
  keepRight,
}

enum NavigationStatus {
  initial,
  loading,
  ready,
  active,
  completed,
  error,
}

enum BottomTab {
  home(icon: Icon(Icons.home), activeIcon: Icon(Icons.home)),
  search(icon: Icon(Icons.search), activeIcon: Icon(Icons.search)),
  myPage(icon: Icon(Icons.people), activeIcon: Icon(Icons.people));

  const BottomTab({
    required this.icon,
    required this.activeIcon,
  });

  final Icon icon;
  final Icon activeIcon;

  // String get title {
  //   switch (this) {
  //     case BottomTab.home:
  //       return S.current.home;
  //     case BottomTab.search:
  //       return S.current.search;
  //     case BottomTab.myPage:
  //       return S.current.myPage;
  //   }
  // }
}

enum BusStatus {
  running("running"),
  inSchool("inSchool");

  const BusStatus(this.serverValue);

  final String serverValue;
}

enum VehicleType {
  suv("suv"),
  van("van"),
  minibus("minibus"),
  large_bus("large_bus"),
  none("");

  const VehicleType(this.sererValue);

  final String sererValue;
}

enum FuelType {
  diesel("diesel"),
  petrol("petrol"),
  electric("electric"),
  hybrid("hybrid"),
  none("");

  const FuelType(this.sererValue);

  final String sererValue;
}

enum VehicleStatus {
  active("active"),
  inactive("inactive"),
  maintenance("maintenance"),
  none("");

  const VehicleStatus(this.sererValue);

  final String sererValue;
}

enum BooleanEnum {
  True("true"),
  False("false");

  const BooleanEnum(this.sererValue);

  final String sererValue;
}

enum UploadStatus { idle, uploading, completed, error }

enum Status {
  scheduled("scheduled"),
  started("started"),
  ended("ended"),
  cancelled("cancelled"),
  none("");

  const Status(this.serverValue);

  final String serverValue;
}

enum WebSocketStatus { connecting, connected, disconnected }

enum AbsenceCategory {
  firstHalf,
  secondHalf,
  fullDay
}

enum TripStatus {
  @JsonValue('not_started')
  notStarted,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('paused')
  paused,
}
