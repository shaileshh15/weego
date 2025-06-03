part of 'maps_bloc.dart';

@freezed
sealed class MapsEvent with _$MapsEvent {
  const factory MapsEvent.initialize(bool withCurrentLocation, List<Stop> stops,  LatLng origin,
      LatLng destination) = _Initialize;
  const factory MapsEvent.mapCreated(GoogleMapController controller) = _MapCreated;
  const factory MapsEvent.drawRoute() = _DrawRoute;
  const factory MapsEvent.getCurrentLocation() = _GetCurrentLocation;
}
