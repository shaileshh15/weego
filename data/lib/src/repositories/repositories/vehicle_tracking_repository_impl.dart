import 'dart:async';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import '../source/web_socket/websocket_data_source.dart';

@Injectable(as: VehicleTrackingRepository)
class VehicleTrackingRepositoryImpl
    with LogMixin
    implements VehicleTrackingRepository {
  final WebSocketDataSource _webSocketDataSource;
  late StreamController<Location> _locationController;

  VehicleTrackingRepositoryImpl(this._webSocketDataSource);

  // @override
  // Stream<Location> get locationStream => _locationController.stream;

  @override
  Future<void> startTracking(int vehicleId) async {
    _locationController = StreamController<Location>.broadcast();
    logD("startTracking");
    await _webSocketDataSource.connectWebSocket(_onLocationReceived);
  }

  @override
  Stream<Location> getLocationStream() {
    //logD("locationStream  ${_locationController.stream.isEmpty}");
    if (_locationController.isClosed) {
      return Stream.empty();
    }
    return _locationController.stream;
  }

  void _onLocationReceived(Location location) {
    if (!_locationController.isClosed) {
      logD("location : $location   ${_locationController.isPaused}");
      _locationController.add(location);
    }
  }

  @override
  Future<void> stopTracking() async {
    await _webSocketDataSource.closeWebSocket();
    logD("stopTracking");
    _locationController.close();
    logD("stopTracking ${_locationController.isClosed}");
  }

  @override
  Future<List<Location>> getPlannedRoute(int vehicleId) async {
    // In a real application, this would fetch data from an API
    // This is a simplified mock implementation
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock planned route
    return [
      Location(id: 1, latitude: "37.7749", longitude: "-122.4194"),
      Location(id: 2, latitude: "37.7831", longitude: "-122.4039"),
      Location(id: 3, latitude: "37.7922", longitude: "-122.4071"),
      Location(id: 4, latitude: "37.8013", longitude: "-122.4167"),
      Location(id: 5, latitude: "37.8083", longitude: "-122.4156"),
    ];
  }

  void dispose() {
    _locationController.close();
  }
}
