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
    @Default(false) bool directionMode,
    Stop? nextStop,
    List<Stop>? allStops,
    String? nextTurnInstruction,
    String? estimatedTimeOfArrival,
    String? estimatedArrivalTime,
    String? distanceToDestination,
    @Default(WebSocketStatus.disconnected) WebSocketStatus socketStatus,
    Location? currentLocation,
    String? error,
    GoogleMapController? mapController,
    RideDetail? rideDetail,
    // New fields for student management
    @Default([]) List<RideStudent> studentsAtCurrentStop,
    @Default([]) List<RideStudent> allStudents,
    @Default(false) bool showStopDetails,
    @Default(false) bool isAtStop,
    Stop? currentStop,
    @Default(0) int completedStopsCount,
    @Default([]) List<Stop> completedStops,
    @Default(false) bool showNavigationPanel,
    String? currentInstruction,
    double? distanceToNextTurn,
    String? nextRoadName,
  }) = _TrackingState;
}