import 'dart:async';
import 'dart:convert';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import '../source/location/location_data_source.dart';
import '../source/web_socket/websocket_data_source.dart';

@Injectable(as: VehicleTrackingRepository)
class VehicleTrackingRepositoryImpl
    with LogMixin
    implements VehicleTrackingRepository {
  final WebSocketDataSource _webSocketDataSource;
  final LocationDataSource _locationDataSource;

  VehicleTrackingRepositoryImpl(
      this._webSocketDataSource, this._locationDataSource);

  @override
  Future<void> startTracking(int tripId) async {
    logD("startTracking $tripId");
    await _webSocketDataSource.connectWebSocket();
    await _webSocketDataSource.subscribeChannel(tripId);
  }

  @override
  Stream<Location?> getLocationStream(int tripId) {
    return _locationDataSource.getLocationStream().map((location) {
      // Format message in the Action Cable format for Rails
      final message = {
        "command": "message",
        "identifier": json.encode(
            {"channel": "TripLocationUpdateChannel", "trip_id": tripId ?? 0}),
        "data": json.encode({
          "latitude": location.latitude,
          "longitude": location.longitude,
          "speed": location.speed,
          "heading": location.heading,
          "timestamp": location.timestamp ?? DateTime.now().toIso8601String()
        })
      };

      // Send data to WebSocket
      _webSocketDataSource.sendMessage(jsonEncode(message));
      logD(
          "Location sent to WebSocket: ${location.latitude}, ${location.longitude}");
      return location;
    });
  }

  @override
  Stream<Location?> getRemoteLocationStream() {
    return _webSocketDataSource.stream.map((data) {
      if (data is String) {
        try {
          Map<String, dynamic> parsedJson = jsonDecode(data);
          if (parsedJson.containsKey('message')) {
            return Location(
                latitude: parsedJson['message']['latitude'].toString(),
                longitude: parsedJson['message']['longitude'].toString(),
                speed: parsedJson['message']['speed'].toString());
          }
        } catch (e) {
          logD("Error parsing JSON string: $e");
        }
      }
      logE("Data $data");
      return null;
    });
  }

  @override
  Future<Location> getCurrentLocation() {
    return _locationDataSource.getCurrentLocation();
  }

  Map<String, dynamic> parseWebSocketMessage(String jsonString) {
    // Parse the outer JSON structure
    Map<String, dynamic> parsedJson = jsonDecode(jsonString);

    // Parse the nested identifier JSON string
    if (parsedJson.containsKey('identifier')) {
      parsedJson['identifier'] = jsonDecode(parsedJson['identifier']);
    }

    // Parse the nested data JSON string
    if (parsedJson.containsKey('data')) {
      parsedJson['data'] = jsonDecode(parsedJson['data']);
    }

    return parsedJson;
  }

  @override
  Future<void> stopTracking(int tripId) async {
    await _webSocketDataSource.unSubscribeChannel(tripId);
    await _webSocketDataSource.closeWebSocket();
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
}
