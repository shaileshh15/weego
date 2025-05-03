import '../../domain.dart';

abstract class VehicleTrackingRepository {
  /// Connects to the WebSocket server and starts receiving location updates
  Future<void> startTracking(int vehicleId);

  /// Disconnects from the WebSocket server
  Future<void> stopTracking();

  /// Stream of location updates received from the WebSocket
  Stream<Location> getLocationStream();

  /// Get the planned route for the vehicle
  Future<List<Location>> getPlannedRoute(int vehicleId);
}
