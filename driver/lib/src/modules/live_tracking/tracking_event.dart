part of 'tracking_bloc.dart';

@freezed
sealed class TrackingEvent with _$TrackingEvent {
  const factory TrackingEvent.initial(int tripeId) = _Initial;
  const factory TrackingEvent.startTracking(int tripeId, String tripStatus) = _StartTracking;
  const factory TrackingEvent.stopTracking(int tripeId, bool shouldEndTrip) = _StopTracking;
  const factory TrackingEvent.fetchTripDetail(int tripId) = _FetchTripDetail;
  const factory TrackingEvent.locationUpdated(Location location) = _LocationUpdated;
  const factory TrackingEvent.progressUpdated(double progress) = _ProgressUpdated;
  const factory TrackingEvent.plannedRouteLoaded(List<Location> route) = _PlannedRouteLoaded;
  const factory TrackingEvent.errorOccurred(String message) = _ErrorOccurred;
  const factory TrackingEvent.mapControllerCreated(GoogleMapController controller, int tripId) = _MapControllerCreated;
  const factory TrackingEvent.toggleDirectionMode() = _ToggleDirectionMode;
  const factory TrackingEvent.socketStatusChanged(WebSocketStatus status) = _SocketStatusChanged;
  const factory TrackingEvent.recalculateRoute(LatLng currentPosition) = _RecalculateRoute;
  // New events for student management
  const factory TrackingEvent.arrivedAtStop(Stop stop) = _ArrivedAtStop;
  const factory TrackingEvent.toggleStudentPickup(RideStudent student) = _ToggleStudentPickup;
  const factory TrackingEvent.toggleStopDetails() = _ToggleStopDetails;
  const factory TrackingEvent.completeStop(Stop stop) = _CompleteStop;
  const factory TrackingEvent.toggleNavigationPanel() = _ToggleNavigationPanel;
  const factory TrackingEvent.updateNavigationInstruction(String instruction, double? distance, String? roadName) = _UpdateNavigationInstruction;
}