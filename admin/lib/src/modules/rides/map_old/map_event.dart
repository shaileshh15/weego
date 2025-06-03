part of 'map_bloc.dart';

@freezed
sealed class MapEvent with _$MapEvent {
  const factory MapEvent.started() = _Started;
  const factory MapEvent.loadRoute({required String rideId}) = _LoadRoute;
  const factory MapEvent.updateCurrentLocation({required LatLng location}) = _UpdateCurrentLocation;
  const factory MapEvent.focusOnStop({required int stopNumber}) = _FocusOnStop;
}
