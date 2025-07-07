import 'dart:async';
import 'dart:math' as math;
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'navigation_data_source.dart';

@Injectable(as: NavigationDataSource)
class NavigationDataSourceImpl implements NavigationDataSource {
  NavigationDataSourceImpl();

  final Map<int, StreamController<TripNavigationState>> _navigationStreams = {};
  final Map<int, TripNavigationState> _navigationStates = {};

  @override
  Future<TripNavigationState> startNavigation(int tripId) async {
    try {
      final state = TripNavigationState(
        status: TripStatus.inProgress,
        currentStopIndex: 0,
        isNavigating: true,
        currentInstruction: 'Trip started - heading to first stop',
      );

      _navigationStates[tripId] = state;
      _broadcastStateUpdate(tripId, state);

      return state;
    } catch (e) {
      throw Exception('Failed to start navigation: $e');
    }
  }

  @override
  Future<TripNavigationState> stopNavigation(int tripId) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      final state = currentState.copyWith(
        status: TripStatus.completed,
        isNavigating: false,
        currentInstruction: 'Trip completed successfully',
      );

      _navigationStates[tripId] = state;
      _broadcastStateUpdate(tripId, state);

      return state;
    } catch (e) {
      throw Exception('Failed to stop navigation: $e');
    }
  }

  @override
  Future<TripNavigationState> updateNavigationState(
    int tripId,
    Location currentLocation,
  ) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      // Calculate navigation update based on current location
      final updatedState = await _calculateNavigationUpdate(
        currentState,
        currentLocation,
      );

      _navigationStates[tripId] = updatedState;
      _broadcastStateUpdate(tripId, updatedState);

      return updatedState;
    } catch (e) {
      throw Exception('Failed to update navigation state: $e');
    }
  }

  Future<TripNavigationState> _calculateNavigationUpdate(
    TripNavigationState currentState,
    Location currentLocation,
  ) async {
    // Generate navigation instruction based on current state
    String instruction = 'Continue navigation';
    double distanceToNextStop = 0.0;
    int estimatedTime = 0;

    // If we have a next stop, calculate distance and time
    if (currentState.nextStop != null) {
      final nextStopLocation = Location(
        latitude: currentState.nextStop?.latitude ?? 0.0,
        longitude: currentState.nextStop?.longitude ?? 0.0,
      );

      distanceToNextStop = _calculateDistance(currentLocation, nextStopLocation);
      estimatedTime = _estimateTime(distanceToNextStop);
      
      // Generate dynamic instruction based on distance
      if (distanceToNextStop < 100) {
        instruction = 'Arriving at ${currentState.nextStop!.name}';
      } else if (distanceToNextStop < 500) {
        instruction = 'Approaching ${currentState.nextStop!.name}';
      } else {
        instruction = 'Continue to ${currentState.nextStop!.name}';
      }
    }

    return currentState.copyWith(
      currentLocation: currentLocation,
      distanceToNextStop: distanceToNextStop,
      estimatedTimeToNextStop: estimatedTime,
      currentInstruction: instruction,
      breadcrumbs: [...currentState.breadcrumbs, currentLocation],
    );
  }

  double _calculateDistance(Location from, Location to) {
    const double earthRadius = 6371000; // Earth radius in meters
    final fromLatitude = from.latitude;
    final fromLongitude = from.longitude;
    final toLatitude = to.latitude;
    final toLongitude = to.longitude;

    final lat1Rad = fromLatitude * (math.pi / 180);
    final lat2Rad = toLatitude * (math.pi / 180);
    final deltaLatRad = (toLatitude - fromLatitude) * (math.pi / 180);
    final deltaLngRad = (toLongitude - fromLongitude) * (math.pi / 180);

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  int _estimateTime(double distanceInMeters) {
    // Assume average speed of 30 km/h in city driving
    const double averageSpeedKmh = 30.0;
    const double averageSpeedMs = averageSpeedKmh * 1000 / 3600;
    return (distanceInMeters / averageSpeedMs).round();
  }

  @override
  Stream<TripNavigationState> getNavigationStateStream(int tripId) {
    if (!_navigationStreams.containsKey(tripId)) {
      _navigationStreams[tripId] = StreamController<TripNavigationState>.broadcast();
    }
    return _navigationStreams[tripId]!.stream;
  }

  @override
  Future<void> markStopAsReached(int tripId, int stopId) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      // Mark current stop as reached
      final updatedState = currentState.copyWith(
        currentInstruction: 'Stop reached - ready to proceed',
      );

      _navigationStates[tripId] = updatedState;
      _broadcastStateUpdate(tripId, updatedState);
    } catch (e) {
      throw Exception('Failed to mark stop as reached: $e');
    }
  }

  @override
  Future<void> markStopAsCompleted(int tripId, int stopId) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      // Move to next stop
      final nextStopIndex = currentState.currentStopIndex + 1;
      final updatedState = currentState.copyWith(
        currentStopIndex: nextStopIndex,
        currentInstruction: 'Proceeding to next stop',
      );

      _navigationStates[tripId] = updatedState;
      _broadcastStateUpdate(tripId, updatedState);
    } catch (e) {
      throw Exception('Failed to mark stop as completed: $e');
    }
  }

  @override
  Future<void> pauseNavigation(int tripId) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      final pausedState = currentState.copyWith(
        status: TripStatus.paused,
        isNavigating: false,
        currentInstruction: 'Navigation paused',
      );

      _navigationStates[tripId] = pausedState;
      _broadcastStateUpdate(tripId, pausedState);
    } catch (e) {
      throw Exception('Failed to pause navigation: $e');
    }
  }

  @override
  Future<void> resumeNavigation(int tripId) async {
    try {
      final currentState = _navigationStates[tripId];
      if (currentState == null) {
        throw Exception('Navigation state not found for trip $tripId');
      }

      final resumedState = currentState.copyWith(
        status: TripStatus.inProgress,
        isNavigating: true,
        currentInstruction: 'Navigation resumed',
      );

      _navigationStates[tripId] = resumedState;
      _broadcastStateUpdate(tripId, resumedState);
    } catch (e) {
      throw Exception('Failed to resume navigation: $e');
    }
  }

  @override
  Future<void> broadcastLocationUpdate(
    int tripId,
    Location location,
    DateTime timestamp,
  ) async {
    try {
      // This method would typically send location updates to a WebSocket or API
      // For now, we'll just update the local state
      final currentState = _navigationStates[tripId];
      if (currentState != null) {
        final updatedState = await _calculateNavigationUpdate(currentState, location);
        _navigationStates[tripId] = updatedState;
        _broadcastStateUpdate(tripId, updatedState);
      }
    } catch (e) {
      throw Exception('Failed to broadcast location update: $e');
    }
  }

  void _broadcastStateUpdate(int tripId, TripNavigationState state) {
    if (_navigationStreams.containsKey(tripId)) {
      _navigationStreams[tripId]!.add(state);
    }
  }

  void dispose() {
    for (final controller in _navigationStreams.values) {
      controller.close();
    }
    _navigationStreams.clear();
    _navigationStates.clear();
  }
}
