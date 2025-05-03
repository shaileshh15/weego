import 'dart:ui';

import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class MapRepository {
  PolylinePoints polylinePoints = PolylinePoints();

  // GoogleMapPolyline googleMapPolyline = new GoogleMapPolyline(apiKey: "here your key");
  Future<RouteData> getRouteData(String rideId) async {
    // Here would be API call to fetch route data
    // For now, we'll return mock data
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

    // Mock data based on the screenshot
    final currentLocation =
    const LatLng(49.183833, -122.845169); // Nagpur coordinates

    // Create mock route points
    final List<LatLng> routePoints = [
      const LatLng(49.183022, -122.851903),
      const LatLng(49.184516, -122.854382),
      const LatLng(49.191890, -122.833545),
      const LatLng(49.191480, -122.804903),
      const LatLng(49.170498, -122.812176),
    ];

    // Create markers for stops
    final Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('current'),
        position: currentLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
      ...routePoints
          .asMap()
          .entries
          .map((entry) {
        final index = entry.key + 1;
        final position = entry.value;
        return Marker(
          markerId: MarkerId('stop$index'),
          position: position,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        );
      }),
    };
    List<LatLng> polylineCoordinates = [];
    // Fetch polyline points
    // PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
    //   "AIzaSyCVfH11gvDSk75rFSG_A-Fpsp6iwkzOJ5E",
    //   PointLatLng(49.183022, -122.851903),
    //   PointLatLng(49.177040, -122.889458),
    //   travelMode: TravelMode.walking,
    // );
    // if (result.points.isNotEmpty) {
    //   for (var point in result.points) {
    //     polylineCoordinates.add(LatLng(point.latitude, point.longitude));
    //   }
    // } else {
    //   print(result.errorMessage);
    // }

    // PolylineId id = PolylineId("poly");
    // Polyline polyline = Polyline(
    //   polylineId: id,
    //   points: polylineCoordinates,
    //   width: 8,
    // );
    // polylines[id] = polyline;

    // Create polyline for route
    final Set<Polyline> polylines = {
      Polyline(
        visible: true,
        polylineId: const PolylineId('route'),
        points: polylineCoordinates,
        color: const Color(0xFF0000FF),
        width: 5,
        jointType: JointType.round,
      ),
    };

    return RouteData(
      routePoints: routePoints,
      currentLocation: currentLocation,
      markers: markers,
      polylines: polylines,
    );
  }

  Future<Set<Marker>> updateVehicleMarker(Set<Marker> currentMarkers,
      LatLng newLocation,) async {
    // Update the vehicle marker position
    final updatedMarkers = currentMarkers
        .where((marker) => marker.markerId.value != 'current')
        .toSet();

    updatedMarkers.add(
      Marker(
        markerId: const MarkerId('current'),
        position: newLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );

    return updatedMarkers;
  }

// _getPolyline() async {
//   PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
//     googleApiKey: googleAPiKey,
//     request: PolylineRequest(
//       origin: PointLatLng(_originLatitude, _originLongitude),
//       destination: PointLatLng(_destLatitude, _destLongitude),
//
//       mode: TravelMode.driving,
//       wayPoints: [PolylineWayPoint(location: "Sabo, Yaba Lagos Nigeria")],
//     ),
//   );
//   if (result.points.isNotEmpty) {
//     result.points.forEach((PointLatLng point) {
//       polylineCoordinates.add(LatLng(point.latitude, point.longitude));
//     });
//   }
//   _addPolyLine();
// }
}

class RouteData {
  final List<LatLng> routePoints;
  final LatLng currentLocation;
  final Set<Marker> markers;
  final Set<Polyline> polylines;

  RouteData({
    required this.routePoints,
    required this.currentLocation,
    required this.markers,
    required this.polylines,
  });
}
