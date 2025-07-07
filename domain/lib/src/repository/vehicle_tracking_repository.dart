import '../../domain.dart';

abstract class VehicleTrackingRepository {
  /// Connects to the WebSocket server and starts receiving location updates
  Future<void> startTracking(int tripId);

  /// Disconnects from the WebSocket server
  Future<void> stopTracking(int tripId);

  /// Stream of location updates received from the Device's GPS
  Stream<Location?> getLocationStream(int tripId); // Device's location stream

  /// Stream of location updates received from the WebSocket
  Stream<Location?> getRemoteLocationStream(); // WebSocket location stream

  /// Get the current location of the vehicle
  Future<Location> getCurrentLocation();

  /// Get the planned route for the vehicle
  Future<List<Location>> getPlannedRoute(int vehicleId);


}
