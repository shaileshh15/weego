import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:location/location.dart' as location;
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

import '../../helper/google_map_directions.dart';

part 'maps_bloc.freezed.dart';

part 'maps_event.dart';

part 'maps_state.dart';

@Injectable()
class MapsBloc extends Bloc<MapsEvent, MapsState> with LogMixin {
  MapsBloc() : super(MapsState.initial()) {
    on<_Initialize>(_onInitialize);
    on<_MapCreated>(_onMapCreated);
    on<_DrawRoute>(_onDrawRoute);
    on<_GetCurrentLocation>(_onGetCurrentLocation);
  }

  final location.Location _location = location.Location();
  Map<PolylineId, Polyline> polylines = {};
  bool withCurrentLocation = false;
  late List<LatLng> waypoints;

  final String _apiKey = "AIzaSyCWfKoNvXypVb9BsM8pW5_IchI-iT2CMps";
  final PolylinePoints _polylinePoints = PolylinePoints();

  void _onInitialize(_Initialize event, Emitter<MapsState> emit) async {
    add(const MapsEvent.getCurrentLocation());
    waypoints = event.stops.map((stop) {
      return LatLng(double.parse(stop.latitude), double.parse(stop.longitude));
    }).toList();
    final Set<Marker> markers = {};

    final startPoint = Marker(
      markerId: MarkerId("School start point"),
      icon: await BitmapDescriptor.asset(
          ImageConfiguration(), Assets.icons.schoolBuilding.path,
          width: 40, height: 40),
      position: event.origin,
      infoWindow: InfoWindow(
        title: 'School start point',
        snippet:
            'Lat: ${event.origin.latitude}, Lng: ${event.origin.longitude}',
      ),
    );

    markers.add(startPoint);
    // Create markers for each waypoint
    for (int i = 0; i < waypoints.length; i++) {
      markers.add(
        Marker(
          markerId: MarkerId('marker_$i'),
          position: waypoints[i],
          infoWindow: InfoWindow(
            title: 'Stop ${i + 1}',
            snippet:
                'Lat: ${waypoints[i].latitude}, Lng: ${waypoints[i].longitude}',
          ),
        ),
      );
    }

    await _getRoutePointsBetweenTwoPoints(
        event.origin, event.destination, markers, emit);
    if (state.mapController != null) {
      LatLngBounds bounds = _calculateBounds(state.waypoints);
      state.mapController!
          .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  void _onMapCreated(_MapCreated event, Emitter<MapsState> emit) {
    emit(state.copyWith(mapController: event.controller));
  }

  Future<void> _onDrawRoute(_DrawRoute event, Emitter<MapsState> emit) async {
    try {
      // Calculate the bounds to fit all waypoints
      if (state.mapController != null) {
        LatLngBounds bounds = _calculateBounds(state.waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Error drawing route: $e'));
    }
  }

  // Get route between two points
  Future<void> _getRoutePointsBetweenTwoPoints(
      LatLng origin,
      LatLng destination,
      Set<Marker> markersPositions,
      Emitter<MapsState> emit) async {
    print(
        "getRoutePointsBetweenTwoPoints origin $origin destination $destination");
    // Set to true when API key is properly configured
    try {
      // List<PolylineWayPoint> wayPoints = markersPositions.map((marker) {
      //   return PolylineWayPoint(
      //     location:
      //         "${marker.position.latitude},${marker.position.longitude}",
      //   );
      // }).toList();
      // final PolylineRequest request = PolylineRequest(
      //   origin: PointLatLng(origin.latitude, origin.longitude),
      //   destination: PointLatLng(destination.latitude, destination.longitude),
      //   wayPoints: wayPoints,
      //   mode: TravelMode.driving,
      //   optimizeWaypoints: true,
      // );
      // // Using PolylinePoints to get the route
      // PolylineResult result =
      //     await _polylinePoints.getRouteBetweenCoordinates(
      //   request: request,
      //   googleApiKey: _apiKey,
      // );
      // print("getRoutePointsBetweenTwoPoints result $result");
      // if (result.points.isNotEmpty) {
      //   // Convert PointLatLng to LatLng for Polyline
      //   List<LatLng> routeCoordinates = result.points
      //       .map((point) => LatLng(point.latitude, point.longitude))
      //       .toList();
      //   print(
      //       "getRoutePointsBetweenTwoPoints routeCoordinates $routeCoordinates");

      List<LatLng> routePoints = await GoogleMapsDirections.getDirections(
        origin: origin,
        destination: destination,
        waypoints: waypoints,
        optimizeWaypoints: true,
      );

      // Add polyline to map
      _addPolyline(routePoints, markersPositions, emit);
     // drawPolyLine(routePoints, markersPositions, emit);
    } catch (e) {
      print("Error getting route: $e");
      // Fallback to straight line if we couldn't get the route
      _addPolyline([origin, destination], markersPositions, emit);
    }
    // Option 2: Fallback route simulation (no API key needed)
    // This creates a slightly curved path to simulate a road route
    // _createSimulatedRoute(origin, destination, index);
  }

  // Add polyline to the map
  void _addPolyline(List<LatLng> points, Set<Marker> markersPositions,
      Emitter<MapsState> emit) {
    // final String polylineId = 'polyline_$index';
    print("update Polylines $points");
    final Polyline polyline = Polyline(
      polylineId: PolylineId(Uuid().v4()),
      color: Colors.blue,
      width: 5,
      points: points,jointType: JointType.round,

    );
    final Set<Polyline> _polylines = {};
    print("update Polylines $polyline");
    _polylines.add(polyline);
    emit(MapsState(
      waypoints: waypoints,
      markers: markersPositions,
      polylines: _polylines,
    ));
  }

  Future<void> drawPolyLine(List<LatLng> polylineCoordinates, Set<Marker> markersPositions,
  Emitter<MapsState> emit) async {
    // Clear existing polylines first
    polylines.clear();

    if (polylineCoordinates.isEmpty) return;

    final String polylineId = 'route_${DateTime.now().millisecondsSinceEpoch}';

    Polyline polyline = Polyline(
      polylineId: PolylineId(polylineId),
      color: Colors.blue,
      points: polylineCoordinates,
      width: 5,
      geodesic: true,
      jointType: JointType.round,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );

    // setState(() {
      polylines[PolylineId(polylineId)] = polyline;
    // });

    // Create a set from the polylines map values
    final Set<Polyline> polylineSet = Set<Polyline>.of(polylines.values);

    emit(state.copyWith(
      waypoints: waypoints,
      markers: markersPositions,
      polylines: polylineSet,
    ));
    // Zoom to fit route on the map
    if (polylineCoordinates.isNotEmpty && state.mapController != null) {
      LatLngBounds bounds = boundsFromLatLngList(polylineCoordinates);
      state.mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
  }

  LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;

    for (LatLng latLng in list) {
      if (x0 == null || latLng.latitude < x0) x0 = latLng.latitude;
      if (x1 == null || latLng.latitude > x1) x1 = latLng.latitude;
      if (y0 == null || latLng.longitude < y0) y0 = latLng.longitude;
      if (y1 == null || latLng.longitude > y1) y1 = latLng.longitude;
    }

    return LatLngBounds(
      northeast: LatLng(x1!, y1!),
      southwest: LatLng(x0!, y0!),
    );
  }


  Future<void> _onGetCurrentLocation(
      _GetCurrentLocation event, Emitter<MapsState> emit) async {
    if (!withCurrentLocation) {
      return;
    }
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      location.PermissionStatus permissionStatus =
          await _location.hasPermission();
      if (permissionStatus == location.PermissionStatus.denied) {
        permissionStatus = await _location.requestPermission();
        if (permissionStatus != location.PermissionStatus.granted) return;
      }

      location.LocationData locationData = await _location.getLocation();
      if (state.mapController != null &&
          locationData.latitude != null &&
          locationData.longitude != null) {
        state.mapController!.animateCamera(CameraUpdate.newLatLng(
          LatLng(locationData.latitude!, locationData.longitude!),
        ));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Error getting location: $e'));
    }
  }

  LatLngBounds _calculateBounds(List<LatLng> points) {
    double? minLat, maxLat, minLng, maxLng;

    for (final point in points) {
      if (minLat == null || point.latitude < minLat) minLat = point.latitude;
      if (maxLat == null || point.latitude > maxLat) maxLat = point.latitude;
      if (minLng == null || point.longitude < minLng) minLng = point.longitude;
      if (maxLng == null || point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat!, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );
  }

  LatLngBounds _calculateBounds1(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}
