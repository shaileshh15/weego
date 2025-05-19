part of 'tracking_bloc.dart';

@freezed
class TrackingEvent with _$TrackingEvent {
  const factory TrackingEvent.startTracking(int vehicleId) = _StartTracking;
  const factory TrackingEvent.stopTracking() = _StopTracking;
  const factory TrackingEvent.fetchTripDetail(int tripId) = _FetchTripDetail;
  const factory TrackingEvent.locationUpdated(Location location) = _LocationUpdated;
  const factory TrackingEvent.progressUpdated(double progress) = _ProgressUpdated;
  const factory TrackingEvent.plannedRouteLoaded(List<Location> route) = _PlannedRouteLoaded;
  const factory TrackingEvent.errorOccurred(String message) = _ErrorOccurred;
  const factory TrackingEvent.mapControllerCreated(GoogleMapController controller) = _MapControllerCreated;
}
