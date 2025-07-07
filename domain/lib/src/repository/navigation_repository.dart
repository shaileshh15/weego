import 'package:domain/domain.dart';

import '../entity/navigation/navigation_direction.dart';
import '../entity/navigation/trip_navigation_state.dart';

abstract class NavigationRepository {
  Future<NavigationRoute> getNavigationRoute({
    required Location origin,
    required Location destination,
    List<Location> waypoints = const [],
  });

  Future<TripNavigationState> startNavigation(int tripId);

  Future<TripNavigationState> stopNavigation(int tripId);

  Future<TripNavigationState> updateNavigationState(
    int tripId,
    Location currentLocation,
  );

  Stream<TripNavigationState> getNavigationStateStream(int tripId);

  Future<void> markStopAsReached(int tripId, int stopId);

  Future<void> markStopAsCompleted(int tripId, int stopId);

  Future<void> broadcastLocation(
    int tripId,
    Location location,
    DateTime timestamp,
  );
}
