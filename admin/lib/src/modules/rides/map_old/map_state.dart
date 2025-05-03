part of 'map_bloc.dart';

@freezed
class MapState with _$MapState {
  const factory MapState.initial() = _MapInitial;
  const factory MapState.loading() = _MapLoading;
  const factory MapState.loaded({
    required List<LatLng> routePoints,
    required LatLng currentLocation,
    required Set<Marker> markers,
    required Set<Polyline> polylines,
  }) = _MapLoaded;
  const factory MapState.error({required String message}) = _MapError;
}
