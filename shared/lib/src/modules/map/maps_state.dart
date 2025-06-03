part of 'maps_bloc.dart';

@freezed
sealed class MapsState with _$MapsState {
  const factory MapsState({
    required List<LatLng> waypoints,
    required Set<Marker> markers,
    required Set<Polyline> polylines,
    GoogleMapController? mapController,
    String? errorMessage,
  }) = _MapsState;

  factory MapsState.initial() => const MapsState(
        waypoints: [],
        markers: {},
        polylines: {},
        mapController: null,
        errorMessage: null,
      );
}
