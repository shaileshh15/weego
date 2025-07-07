part of 'tracking_bloc.dart';

@freezed
sealed class TrackingEvent with _$TrackingEvent {
  const factory TrackingEvent.startTracking(int tripId) = _StartTracking;
  const factory TrackingEvent.stopTracking(int tripId) = _StopTracking;
  const factory TrackingEvent.fetchTripDetails(int tripId, int studentId) = _FetchTripDetails;
  const factory TrackingEvent.locationUpdated(Location location) = _LocationUpdated;
  const factory TrackingEvent.progressUpdated(double progress) = _ProgressUpdated;
  const factory TrackingEvent.plannedRouteLoaded(List<Location> route, int tripId) = _PlannedRouteLoaded;
  const factory TrackingEvent.errorOccurred(String message) = _ErrorOccurred;
  const factory TrackingEvent.mapControllerCreated(GoogleMapController controller, int tripId, int studentId) = _MapControllerCreated;
  const factory TrackingEvent.socketStatusChanged(WebSocketStatus status) = _SocketStatusChanged;
}
