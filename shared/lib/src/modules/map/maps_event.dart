part of 'maps_bloc.dart';

@freezed
class MapsEvent with _$MapsEvent {
  const factory MapsEvent.initialize(bool withCurrentLocation, List<Stop> stops) = _Initialize;
  const factory MapsEvent.mapCreated(GoogleMapController controller) = _MapCreated;
  const factory MapsEvent.drawRoute() = _DrawRoute;
  const factory MapsEvent.getCurrentLocation() = _GetCurrentLocation;
}
