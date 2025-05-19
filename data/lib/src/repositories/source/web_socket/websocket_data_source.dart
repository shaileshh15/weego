import 'dart:async';

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter/cupertino.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

abstract class WebSocketDataSource {
  Future<void> connectWebSocket(Function(Location location) onLocationReceived);

  Future<void> closeWebSocket();
}

@Injectable(as: WebSocketDataSource)
class WebSocketDataSourceImpl with LogMixin implements WebSocketDataSource {
  WebSocketChannel? _channel;
  Timer? _mockTimer; // For testing with dummy data
  final AppPreferences _appPreferences;

  WebSocketDataSourceImpl(this._appPreferences);

  @override
  Future<void> closeWebSocket() async {
    logD("closeWebSocket channel: ${_channel != null}");

    if (_channel != null) {
      await _channel!.sink.close();
      _channel = null;
    }
    logD("WebSocket closed channel: ${_channel != null}");
    if (_mockTimer != null) {
      logD("Canceling timer that was active: ${_mockTimer!.isActive}");
      _mockTimer!.cancel();

      // Verify the timer was canceled
      logD("Timer canceled, is now active: ${_mockTimer!.isActive}");

      _mockTimer = null;
      logD("Timer set to null");
    } else {
      logD("_mockTimer was already null when closing");
    }
  }

  @override
  Future<void> connectWebSocket(
      Function(Location location) onLocationReceived) async {
    // In a real implementation, connect to an actual WebSocket
    // try {
    //   logD("connectWebSocket");
    //   // For testing, we'll use dummy data instead of a real WebSocket
    //   //_setupMockLocationUpdates("1", onLocationReceived);
    // } catch (e) {
    //   throw Exception('WebSocket connection failed: $e');
    // }
    Uri url = Uri.parse(UrlConstants.appApiWebSocketBaseUrl).replace(
      queryParameters: {
        "token": _appPreferences.token, // Replace with the actual token
      },
    );
    logD("connectWebSocket with url: ${url}");
    _channel = WebSocketChannel.connect(url);
    logD("connectWebSocket _channel: ${_channel != null}");
    _channel!.stream.listen((message) {
      final List<String> splited = message.toString().split(',');
      logD("Received message: $message");
      var loc = Location(latitude: splited[0], longitude: splited[1]);
      onLocationReceived(loc);
    });
  }

  Location processMessage(String message) {
    late String latitude;
    late String longitude;
    final List<String> locationParts = message.split(',');
    if (locationParts.length == 2) {
      // latitude = double.tryParse(locationParts[0]) ?? 0;
      // longitude = double.tryParse(locationParts[1]) ?? 0;
      latitude = locationParts[0];
      longitude = locationParts[1];
    }
    return Location(latitude: latitude, longitude: longitude);
  }

  // Mock WebSocket data for testing
  void _setupMockLocationUpdates(
      String vehicleId, Function(Location) onLocationReceived) {
    // Create dummy route data
    logD("_setupMockLocationUpdates");
    final List<Location> dummyRoute = _createDummyRoute();
    int currentIndex = 0;

    // Make sure any existing timer is canceled first
    _mockTimer?.cancel();
    _mockTimer = null;

    logD("Creating new timer");
    _mockTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      // First check if we should still be running
      if (timer != _mockTimer) {
        logD("Timer mismatch, canceling this timer");
        timer.cancel();
        return;
      }

      if (currentIndex < dummyRoute.length) {
        logD("Sending mock location ${currentIndex + 1}/${dummyRoute.length}");
        onLocationReceived(dummyRoute[currentIndex]);
        currentIndex++;
      } else {
        // Loop back to beginning with slight variations
        logD("Route completed, resetting index");
        currentIndex = 0;
        // Optionally recreate the route for variation
      }
    });

    logD("Mock timer setup complete, timer active: ${_mockTimer?.isActive}");
  }

  List<Location> _createDummyRoute() {
    // Create a route with waypoints in a realistic path
    // This will simulate a vehicle moving along a route
    final List<Location> route = [];

    // Starting point
    double lat = 37.7749;
    double lng = -122.4194;

    // Create 50 waypoints with realistic movement
    for (int i = 0; i < 50; i++) {
      // Add small random movement to simulate real GPS data
      lat += 0.0002 * (i % 2 == 0 ? 1 : -1) + (0.00005 * (2 * _random() - 1));
      lng += 0.0003 * (i % 3 == 0 ? 1 : -1) + (0.00005 * (2 * _random() - 1));

      // Calculate heading based on movement direction
      double heading = (i % 4) * 90.0;

      route.add(Location(
        latitude: lat.toString(),
        longitude: lng.toString(),
        speed: (30 + (10 * _random())).toString(),
      ));
    }

    return route;
  }

  double _random() =>
      DateTime.now().millisecondsSinceEpoch.remainder(100) / 100;
}
