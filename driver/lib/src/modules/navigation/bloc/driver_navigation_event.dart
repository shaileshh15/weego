part of 'driver_navigation_bloc.dart';

@freezed
sealed class DriverNavigationEvent with _$DriverNavigationEvent {
  const factory DriverNavigationEvent.initializeNavigation(int tripId) = _InitializeNavigation;

  const factory DriverNavigationEvent.startTrip() = _StartTrip;

  const factory DriverNavigationEvent.endTrip(bool shouldEndTrip) = _EndTrip;

  const factory DriverNavigationEvent.locationUpdated(Location location) = _LocationUpdated;

  const factory DriverNavigationEvent.markStopAsCompleted(int stopId) = _MarkStopAsCompleted;

  const factory DriverNavigationEvent.proceedToNextStop() = _ProceedToNextStop;

  const factory DriverNavigationEvent.calculateRoute({
    required Location origin,
    required Location destination,
  }) = _CalculateRoute;

  const factory DriverNavigationEvent.navigationInstructionUpdated(
    List<NavigationInstruction> instructions,
  ) = _NavigationInstructionUpdated;

  const factory DriverNavigationEvent.showStudentDetails() = _ShowStudentDetails;

  const factory DriverNavigationEvent.updateNavigationState({
    bool? showStudentDetails,
  }) = _UpdateNavigationState;

  const factory DriverNavigationEvent.errorOccurred(String message) = _ErrorOccurred;

  const factory DriverNavigationEvent.pauseTrip() = _PauseTrip;

  const factory DriverNavigationEvent.resumeTrip() = _ResumeTrip;

  const factory DriverNavigationEvent.confirmEndTrip() = _ConfirmEndTrip;

  const factory DriverNavigationEvent.reroute({
    required Location currentLocation,
    required Location destination,
  }) = _Reroute;

  const factory DriverNavigationEvent.voiceInstructionRequested() = _VoiceInstructionRequested;

  const factory DriverNavigationEvent.updateStudentStatus({
    required int studentId,
    required String status,
    required int stopId,
  }) = _UpdateStudentStatus;

  const factory DriverNavigationEvent.offRouteDetected({
    required Location currentLocation,
    required Location intendedDestination,
  }) = _OffRouteDetected;
}
