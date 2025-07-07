import 'package:domain/domain.dart';

abstract class NavigationDataSource {
  Future<TripNavigationState> startNavigation(int tripId);
  Future<TripNavigationState> stopNavigation(int tripId);
  Future<TripNavigationState> updateNavigationState(int tripId, Location currentLocation);
  Stream<TripNavigationState> getNavigationStateStream(int tripId);
  Future<void> markStopAsReached(int tripId, int stopId);
  Future<void> markStopAsCompleted(int tripId, int stopId);
  Future<void> pauseNavigation(int tripId);
  Future<void> resumeNavigation(int tripId);
  Future<void> broadcastLocationUpdate(int tripId, Location location, DateTime timestamp);
}

abstract class GoogleMapsDataSource {
  Future<NavigationRoute> getDirections({
    required Location origin,
    required Location destination,
    List<Location> waypoints = const [],
  });
}
