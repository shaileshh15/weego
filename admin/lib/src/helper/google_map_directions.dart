// import 'dart:async';
// import 'package:flutter/foundation.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:js/js.dart';
//
// // Define proper JS classes for the Google Maps API
// @JS('google.maps.DirectionsService')
// class DirectionsService {
//   external DirectionsService();
//   external void route(DirectionsRequest request, Function callback);
// }
//
// @JS()
// @anonymous
// class DirectionsRequest {
//   external factory DirectionsRequest({
//     dynamic origin,
//     dynamic destination,
//     dynamic travelMode,
//     List<dynamic> waypoints,
//     bool optimizeWaypoints,
//   });
// }
//
// @JS('google.maps.TravelMode.DRIVING')
// external dynamic get drivingMode;
//
// // Define a proper LatLng literal class that Google Maps expects
// @JS()
// @anonymous
// class LatLngLiteral {
//   external factory LatLngLiteral({
//     double lat,
//     double lng
//   });
// }
//
// // Define a waypoint class
// @JS()
// @anonymous
// class DirectionsWaypoint {
//   external factory DirectionsWaypoint({
//     dynamic location,
//     bool stopover
//   });
// }
//
// class GoogleMapsDirections {
//   static Future<List<LatLng>> getDirections({
//     required LatLng origin,
//     required LatLng destination,
//     required List<LatLng> waypoints,
//     required bool optimizeWaypoints,
//   }) async {
//     if (!kIsWeb) {
//       throw UnsupportedError('This method is only available on the web platform');
//     }
//
//     final completer = Completer<List<LatLng>>();
//
//     try {
//       // Create proper LatLngLiteral objects for origin and destination
//       final originLatLng = LatLngLiteral(
//           lat: origin.latitude,
//           lng: origin.longitude
//       );
//
//       final destinationLatLng = LatLngLiteral(
//           lat: destination.latitude,
//           lng: destination.longitude
//       );
//
//       // Create waypoints properly
//       final List<DirectionsWaypoint> waypointsList = waypoints.map((waypoint) {
//         return DirectionsWaypoint(
//             location: LatLngLiteral(
//                 lat: waypoint.latitude,
//                 lng: waypoint.longitude
//             ),
//             stopover: true
//         );
//       }).toList();
//
//       // Create the request
//       final request = DirectionsRequest(
//         origin: originLatLng,
//         destination: destinationLatLng,
//         travelMode: drivingMode,
//         waypoints: waypointsList,
//         optimizeWaypoints: optimizeWaypoints,
//       );
//
//       final directionsService = DirectionsService();
//
//       directionsService.route(request, allowInterop((result, status) {
//         if (status == 'OK') {
//           final List<LatLng> points = [];
//
//           try {
//             if (result.routes != null && result.routes.length > 0) {
//               final route = result.routes[0];
//
//               if (route.legs != null) {
//                 for (var i = 0; i < route.legs.length; i++) {
//                   final leg = route.legs[i];
//
//                   if (leg.steps != null) {
//                     for (var j = 0; j < leg.steps.length; j++) {
//                       final step = leg.steps[j];
//
//                       if (step.polyline != null && step.polyline.points != null) {
//                         final pointsStr = step.polyline.points;
//                         final decodedPoints = _decodePolyline(pointsStr);
//                         points.addAll(decodedPoints);
//                       }
//                     }
//                   }
//                 }
//               }
//
//               completer.complete(points);
//             } else {
//               completer.completeError('No routes found');
//             }
//           } catch (e) {
//             completer.completeError('Error parsing directions result: $e');
//           }
//         } else {
//           completer.completeError('Directions request failed with status: $status');
//         }
//       }));
//     } catch (e) {
//       completer.completeError('Error getting directions: $e');
//     }
//
//     return completer.future;
//   }
//
//   // Helper method to decode Google's polyline encoding
//   static List<LatLng> _decodePolyline(String encoded) {
//     List<LatLng> points = [];
//     int index = 0, len = encoded.length;
//     int lat = 0, lng = 0;
//
//     while (index < len) {
//       int b, shift = 0, result = 0;
//       do {
//         b = encoded.codeUnitAt(index++) - 63;
//         result |= (b & 0x1f) << shift;
//         shift += 5;
//       } while (b >= 0x20);
//       int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
//       lat += dlat;
//
//       shift = 0;
//       result = 0;
//       do {
//         b = encoded.codeUnitAt(index++) - 63;
//         result |= (b & 0x1f) << shift;
//         shift += 5;
//       } while (b >= 0x20);
//       int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
//       lng += dlng;
//
//       points.add(LatLng(lat / 1E5, lng / 1E5));
//     }
//
//
//     // Filter out any duplicate or very close points to reduce density
//     if (points.length > 50) {
//       List<LatLng> filteredPoints = [];
//       LatLng? lastPoint;
//
//       for (var point in points) {
//         if (lastPoint == null ||
//             (point.latitude - lastPoint.latitude).abs() > 0.0001 ||
//             (point.longitude - lastPoint.longitude).abs() > 0.0001) {
//           filteredPoints.add(point);
//           lastPoint = point;
//         }
//       }
//
//       return filteredPoints;
//     }
//     return points;
//   }
// }
//
//
//
//
//




import 'dart:async';
import 'dart:js_util';
// import 'dart:js_interop';
import 'package:flutter/foundation.dart';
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