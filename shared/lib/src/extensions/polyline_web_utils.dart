// import '../modules/map/utils/network_util.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart'
//     as web_polyline_points;
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../modules/map/utils/polyline_request.dart';
//
//
// extension PolylineWebUtils on web_polyline_points.PolylinePoints {
//   Future<Map<PolylineId, Polyline>> getPolylineWithWaypoints({
//     required String apiKey,
//     required List<LatLng> wayPoints,
//     Color color = Colors.blue,
//     int width = 5,
//   }) async {
//     if (wayPoints.length <= 1) {
//       return {};
//     }
//
//     final source = LatLng(wayPoints.first.latitude, wayPoints.first.longitude);
//     final destination =
//         LatLng(wayPoints.last.latitude, wayPoints.last.longitude);
//
//     String wayPointString = "";
//     for (int i = 1; i < wayPoints.length - 1; i++) {
//       wayPointString += "${wayPoints[i].latitude},${wayPoints[i].longitude}";
//       if (i != wayPoints.length - 1) {
//         wayPointString += "|";
//       }
//     }
//
//     final results = await NetworkUtil().getRouteBetweenCoordinates(
//       googleApiKey: apiKey,
//       request: WebPolylineRequest(
//         origin:
//             web_polyline_points.PointLatLng(source.latitude, source.longitude),
//         destination: web_polyline_points.PointLatLng(
//             destination.latitude, destination.longitude),
//         mode: web_polyline_points.TravelMode.driving,
//         avoidHighways: false,
//         avoidFerries: true,
//         alternatives: true,
//         avoidTolls: false,
//         optimizeWaypoints: true,
//         wayPoints: [
//           web_polyline_points.PolylineWayPoint(location: wayPointString)
//         ],
//       ),
//     );
//     web_polyline_points.PolylineResult result = results.first;
//
//     if (result.points.isEmpty) {
//       return {};
//     }
//
//     List<LatLng> polylineCoordinates = result.points
//         .map((point) => LatLng(point.latitude, point.longitude))
//         .toList();
//
//     PolylineId id = PolylineId("poly");
//     Polyline polyline = Polyline(
//       polylineId: id,
//       color: color,
//       points: polylineCoordinates,
//       width: width,
//     );
//
//     return {id: polyline};
//   }
// }
