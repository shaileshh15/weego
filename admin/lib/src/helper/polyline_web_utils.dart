import 'package:admin/src/utils/maps/network_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart'
    as web_polyline_points;
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../utils/maps/point_lat_lng.dart';
import '../utils/maps/utils/polyline_request.dart';
import '../utils/maps/utils/polyline_result.dart';
import '../utils/maps/utils/polyline_waypoint.dart';
import '../utils/maps/utils/request_enums.dart';

extension PolylineWebUtils on web_polyline_points.PolylinePoints {
  Future<Map<PolylineId, Polyline>> getPolylineWithWaypoints({
    required String apiKey,
    required List<LatLng> wayPoints,
    Color color = Colors.blue,
    int width = 5,
  }) async {
    print("#################### Started getPolylineWithWaypoints ${wayPoints.length}");
    if (wayPoints.length <= 1) {
      return {};
    }

    final source = LatLng(wayPoints.first.latitude, wayPoints.first.longitude);
    final destination =
        LatLng(wayPoints.last.latitude, wayPoints.last.longitude);

    String wayPointString = "";
    for (int i = 1; i < wayPoints.length - 1; i++) {
      wayPointString += "${wayPoints[i].latitude},${wayPoints[i].longitude}";
      if (i != wayPoints.length - 1) {
        wayPointString += "|";
      }
    }

    PolylineResult result = await NetworkUtil()
        .getRouteBetweenCoordinates(
          googleApiKey: apiKey,
          request: WebPolylineRequest(
            origin: PointLatLng(source.latitude, source.longitude),
            destination:
                PointLatLng(destination.latitude, destination.longitude),
            mode: TravelMode.driving,
            avoidHighways: false,
            avoidFerries: true,
            alternatives: true,
            avoidTolls: false,
            optimizeWaypoints: true,
            wayPoints: [PolylineWayPoint(location: wayPointString)],
          ),
        )
        .then((value) => value.first);

    if (result.points.isEmpty) {
      print("debug: ${result.errorMessage}");
      return {};
    }

    List<LatLng> polylineCoordinates = result.points
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();

    PolylineId id = PolylineId("poly");
    Polyline polyline = Polyline(
      polylineId: id,
      color: color,
      points: polylineCoordinates,
      width: width,
    );
    print("Ended getPolylineWithWaypoints  $polyline");
    return {id: polyline};
  }
}
