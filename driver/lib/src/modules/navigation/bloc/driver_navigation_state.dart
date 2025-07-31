part of 'driver_navigation_bloc.dart';

@freezed
sealed class DriverNavigationState with _$DriverNavigationState {
  const factory DriverNavigationState.initial() = Initial;

  const factory DriverNavigationState.loading() = Loading;

  const factory DriverNavigationState.loaded({
    required RideDetail rideDetail,
    required Location? currentLocation,
    required int currentStopIndex,
    required List<RideStudent> studentsAtCurrentStop,
    required List<gmaps.LatLng> polylinePoints,
    required List<NavigationInstruction> navigationInstructions,
    required Duration? timeToNextStop,
    required double? distanceToNextStop,
    @Default(false) bool isNavigationActive,
    @Default(false) bool isStartingTrip,
    @Default(false) bool hasArrivedAtCurrentStop,
    @Default(false) bool showStudentDetails,
    @Default([]) List<int> completedStopIds,
    @Default(false) bool isPaused,
    @Default(false) bool isOffRoute,
    @Default(false) bool isRerouting,
    @Default(false) bool showEndTripConfirmation,
    @Default(NavigationMode.standard) NavigationMode navigationMode,
    NavigationInstruction? currentInstruction,
    String? rerouteReason,
    double? speedKmh,
    String? estimatedArrivalTime,
  }) = Loaded;

  const factory DriverNavigationState.error(String message) = Error;
}


