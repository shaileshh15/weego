part of 'tracking_bloc.dart';

@freezed
sealed class TrackingState with _$TrackingState {
  const factory TrackingState({
    String? toastMessage,
    @Default({}) Set<Marker> markers,
    @Default({}) Set<Polyline> polylines,
    @Default([]) List<Location> locationHistory,
    @Default(0.0) double progress,
    @Default(false) bool isLoading,
    @Default(false) bool directionMode, // Default to true for direction mode
    Stop? nextStop,                    // The next stop on the route
    List<Stop>? allStops,              // All stops in order
    String? nextTurnInstruction,       // Next turn instruction
    String? estimatedTimeOfArrival,    // ETA (e.g., "10 min")
    String? estimatedArrivalTime,      // Arrival time (e.g., "3:42 am")
    String? distanceToDestination,     // Distance (e.g., "421 km")
    @Default(WebSocketStatus.disconnected) WebSocketStatus socketStatus,
    Location? currentLocation,
    String? error,
    GoogleMapController? mapController,
    RideDetail? rideDetail,
  }) = _TrackingState;
}
