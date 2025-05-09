import 'dart:async';
import 'dart:js_util';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:js/js.dart';

@JS('google.maps.DirectionsService')
class DirectionsService {
  external DirectionsService();
  external void route(DirectionsRequest request, void Function(dynamic, String) callback);
}

@JS()
@anonymous
class DirectionsRequest {
  external factory DirectionsRequest({
    dynamic origin,
    dynamic destination,
    dynamic travelMode,
    List<dynamic> waypoints,
    bool optimizeWaypoints,
  });
}

@JS('google.maps.TravelMode.DRIVING')
external dynamic get drivingMode;

class GoogleMapsDirections {
  static Future<List<LatLng>> getDirections({
    required LatLng origin,
    required LatLng destination,
    required List<LatLng> waypoints,
    required bool optimizeWaypoints,
  }) async {
    if (!kIsWeb) {
      throw UnsupportedError('This method is only available on the web platform');
    }

    final completer = Completer<List<LatLng>>();

    try {
      // Convert waypoints to the format expected by the API
      final waypointsList = waypoints.map((waypoint) =>
          jsify({'location': {'lat': waypoint.latitude, 'lng': waypoint.longitude}})
      ).toList();

      final request = DirectionsRequest(
        origin: jsify({'lat': origin.latitude, 'lng': origin.longitude}),
        destination: jsify({'lat': destination.latitude, 'lng': destination.longitude}),
        travelMode: drivingMode,
        waypoints: waypointsList,
        optimizeWaypoints: optimizeWaypoints,
      );

      final directionsService = DirectionsService();

      directionsService.route(request, allowInterop((result, status) {
        if (status == 'OK') {
          final List<LatLng> points = [];

          // Extract the route points
          final routes = getProperty(result, 'routes');
          if (routes != null && getProperty(routes, 'length') > 0) {
            final route = getProperty(routes, '0');
            final legs = getProperty(route, 'legs');
            final legsLength = getProperty(legs, 'length');

            for (var i = 0; i < legsLength; i++) {
              final leg = getProperty(legs, i.toString());
              final steps = getProperty(leg, 'steps');
              final stepsLength = getProperty(steps, 'length');

              for (var j = 0; j < stepsLength; j++) {
                final step = getProperty(steps, j.toString());
                final path = getProperty(step, 'path');
                if (path != null) {
                  final pathLength = getProperty(path, 'length');
                  for (var k = 0; k < pathLength; k++) {
                    final point = getProperty(path, k.toString());
                    final lat = getProperty(point, 'lat')();
                    final lng = getProperty(point, 'lng')();
                    points.add(LatLng(lat, lng));
                  }
                } else {
                  // If path is not available, use start and end locations
                  final startLat = getProperty(getProperty(step, 'start_location'), 'lat')();
                  final startLng = getProperty(getProperty(step, 'start_location'), 'lng')();
                  final endLat = getProperty(getProperty(step, 'end_location'), 'lat')();
                  final endLng = getProperty(getProperty(step, 'end_location'), 'lng')();

                  points.add(LatLng(startLat, startLng));
                  points.add(LatLng(endLat, endLng));
                }
              }
            }

            completer.complete(points);
          } else {
            completer.completeError('No routes found');
          }
        } else {
          completer.completeError('Directions request failed with status: $status');
        }
      }));
    } catch (e) {
      completer.completeError('Error getting directions: $e');
    }

    return completer.future;
  }
}