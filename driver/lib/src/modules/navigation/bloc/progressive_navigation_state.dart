part of 'progressive_navigation_bloc.dart';

@freezed
class ProgressiveNavigationState with _$ProgressiveNavigationState {
  /// Initial state
  const factory ProgressiveNavigationState.initial() = Initial;

  /// Loading state while fetching route data
  const factory ProgressiveNavigationState.loading() = Loading;

  /// Loaded state with progressive navigation data
  const factory ProgressiveNavigationState.loaded({
    required RideDetail rideDetail,
    required Location currentLocation,
    required List<RouteSegment> routeSegments,
    required int activeSegmentIndex,
    required Set<gmaps.Polyline> polylines,
    required Set<gmaps.Marker> markers,
    required gmaps.LatLng vehiclePosition,
    required double totalDistance,
    required int estimatedDuration,
    required bool isNavigationActive,
    required double vehicleSpeed,
    required double distanceToNextStop,
    required String currentLane,
    @Default(false) bool isStartingTrip,
    @Default(false) bool hasArrivedAtCurrentStop,
    @Default(false) bool allStopsCompleted,
  }) = Loaded;

  /// Error state
  const factory ProgressiveNavigationState.error(String message) = Error;
}