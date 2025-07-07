import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import '../datasource/navigation_data_source.dart';
import '../repositories/source/web_socket/websocket_data_source.dart';

@Injectable(as: NavigationRepository)
class NavigationRepositoryImpl implements NavigationRepository {
  const NavigationRepositoryImpl(
    this._navigationDataSource,
    this._googleMapsDataSource,
    this._webSocketDataSource,
  );

  final NavigationDataSource _navigationDataSource;
  final GoogleMapsDataSource _googleMapsDataSource;
  final WebSocketDataSource _webSocketDataSource;

  @override
  Future<NavigationRoute> getNavigationRoute({
    required Location origin,
    required Location destination,
    List<Location> waypoints = const [],
  }) async {
    try {
      return await _googleMapsDataSource.getDirections(
        origin: origin,
        destination: destination,
        waypoints: waypoints,
      );
    } catch (e) {
      throw Exception('Failed to get navigation route: $e');
    }
  }

  @override
  Future<TripNavigationState> startNavigation(int tripId) async {
    try {
      final state = await _navigationDataSource.startNavigation(tripId);

      // Broadcast navigation start to WebSocket using existing interface
      final message = {
        'type': 'navigation_started',
        'trip_id': tripId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));

      return state;
    } catch (e) {
      throw Exception('Failed to start navigation: $e');
    }
  }

  @override
  Future<TripNavigationState> stopNavigation(int tripId) async {
    try {
      final state = await _navigationDataSource.stopNavigation(tripId);

      // Broadcast navigation stop to WebSocket using existing interface
      final message = {
        'type': 'navigation_stopped',
        'trip_id': tripId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));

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
      final state = await _navigationDataSource.updateNavigationState(
        tripId,
        currentLocation,
      );

      // Broadcast location update to WebSocket using existing interface
      final message = {
        'type': 'location_update',
        'trip_id': tripId,
        'latitude': currentLocation.latitude,
        'longitude': currentLocation.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));

      return state;
    } catch (e) {
      throw Exception('Failed to update navigation state: $e');
    }
  }

  @override
  Stream<TripNavigationState> getNavigationStateStream(int tripId) {
    return _navigationDataSource.getNavigationStateStream(tripId);
  }

  @override
  Future<void> markStopAsReached(int tripId, int stopId) async {
    try {
      await _navigationDataSource.markStopAsReached(tripId, stopId);

      // Broadcast stop reached to WebSocket using existing interface
      final message = {
        'type': 'stop_reached',
        'trip_id': tripId,
        'stop_id': stopId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));
    } catch (e) {
      throw Exception('Failed to mark stop as reached: $e');
    }
  }

  @override
  Future<void> markStopAsCompleted(int tripId, int stopId) async {
    try {
      await _navigationDataSource.markStopAsCompleted(tripId, stopId);

      // Broadcast stop completed to WebSocket using existing interface
      final message = {
        'type': 'stop_completed',
        'trip_id': tripId,
        'stop_id': stopId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));
    } catch (e) {
      throw Exception('Failed to mark stop as completed: $e');
    }
  }

  @override
  Future<void> broadcastLocation(
    int tripId,
    Location location,
    DateTime timestamp,
  ) async {
    try {
      // Broadcast location to WebSocket for real-time tracking
      final message = {
        'type': 'location_broadcast',
        'trip_id': tripId,
        'latitude': location.latitude,
        'longitude': location.longitude,
        'timestamp': timestamp.toIso8601String(),
        'speed': location.speed ?? 0.0,
        'bearing': 0.0, // Bearing not available in Location model
      };
      await _webSocketDataSource.sendMessage(jsonEncode(message));
    } catch (e) {
      throw Exception('Failed to broadcast location: $e');
    }
  }
}
