part of 'map_bloc.dart';

@freezed
sealed class MapState with _$MapState {
  const factory MapState.initial() = MapInitial;
  const factory MapState.loading() = MapLoading;
  const factory MapState.loaded({
    required List<LatLng> routePoints,
    required LatLng currentLocation,
    required Set<Marker> markers,
    required Set<Polyline> polylines,
  }) = MapLoaded;
  const factory MapState.error({required String message}) = MapError;
}
