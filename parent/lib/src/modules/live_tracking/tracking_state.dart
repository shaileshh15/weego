part of 'tracking_bloc.dart';

@freezed
sealed class TrackingState with _$TrackingState {
  const factory TrackingState({
    @Default(false) bool isLoading,
    @Default([]) List<Location> locationHistory,
    Location? currentLocation,
    @Default({}) Set<Marker> markers,
    @Default({}) Set<Polyline> polylines,
    @Default(0.0) double progress,
    @Default(null) String? error,
    @Default([]) List<Location> plannedRoute,
    GoogleMapController? mapController,
    @Default(WebSocketStatus.disconnected) WebSocketStatus socketStatus,
    Child? child,
    RideDetail? ride,
  }) = _TrackingState;
}
