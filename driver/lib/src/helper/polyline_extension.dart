import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

extension PolylineUtils on PolylinePoints{
  Future<Map<PolylineId, Polyline>> getPolylineWithWaypoints({
    required String apiKey,
    required List<LatLng> wayPoints,
    Color color = Colors.blue,
    int width = 5,
  }) async {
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
    //check for Platform only for iOS and android

    if (!kIsWeb) {
      PolylineResult result = await getRouteBetweenCoordinates(
        googleApiKey: apiKey,
        request: PolylineRequest(
          origin: PointLatLng(source.latitude, source.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          mode: TravelMode.driving,
          avoidHighways: false,
          avoidFerries: true,
          alternatives: true,
          avoidTolls: false,
          optimizeWaypoints: true,
          wayPoints: [PolylineWayPoint(location: wayPointString)],
        ),
      );
      print("Result distanceTexts : - ${result.distanceTexts?.map((e) => e,)}");
      print("Result durationTexts : - ${result.durationTexts?.map((e) => e,)}");
      print("Result status : - ${result.status}");
      print("Result durationTexts : - ${result.durationTexts?.map((e) => e,)}");
      if (result.points.isEmpty) {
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

      return {id: polyline};
    } else {
      return {};
    }
  }
}
