import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:location/location.dart' as location;
import 'package:shared/shared.dart';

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

  Map<MarkerId, Marker> markers = {};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();
  bool withCurrentLocation = false;

  void _onInitialize(_Initialize event, Emitter<MapsState> emit) async {
    add(const MapsEvent.getCurrentLocation());
    final List<LatLng> waypoints = event.stops.map((stop) {
      return LatLng(double.parse(stop.latitude), double.parse(stop.longitude));
    }).toList();
    //     final List<LatLng> waypoints = [
    //     const LatLng(49.183022, -122.851903),
    // const LatLng(49.184516, -122.854382),
    // const LatLng(49.191890, -122.833545),
    // const LatLng(49.191480, -122.804903),
    // const LatLng(49.170498, -122.812176),
    // const LatLng(49.169401, -122.808865),
    // ];

    final Set<Marker> markers = {};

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
    // Map<PolylineId, Polyline> polyline =
    //     await polylinePoints.getPolylineWithWaypoints(
    //   apiKey: GoogleConstant.googleApiKey2,
    //   wayPoints: state.waypoints,
    // );
    // emit(state.copyWith(
    //   waypoints: waypoints,
    //   markers: markers,
    //   polylines: Set<Polyline>.of(polyline.values),
    // ));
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
      //logD("waypoints: ${state.waypoints}");

      // Map<PolylineId, Polyline> polyline =
      //     await polylinePoints.getPolylineWithWaypoints(
      //   apiKey: GoogleConstant.googleApiKey2,
      //   wayPoints: state.waypoints,
      // );
      // // await _getPolyline(state.waypoints);
      // emit(state.copyWith(
      //   polylines: Set<Polyline>.of(polyline.values),
      // ));
      // // Calculate the bounds to fit all waypoints
      // if (state.mapController != null) {
      //   LatLngBounds bounds = _calculateBounds(state.waypoints);
      //   state.mapController!
      //       .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      // }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Error drawing route: $e'));
    }
  }

  // _addPolyLine() {
  //   PolylineId id = PolylineId("poly");
  //   Polyline polyline = Polyline(
  //       polylineId: id,
  //       color: Colors.blue,
  //       points: polylineCoordinates,
  //       width: 5);
  //   polylines[id] = polyline;
  // }
  //
  // _getPolyline(List<LatLng> wayPoints) async {
  //   // logD("waypoints: ${wayPoints.length}");
  //   if (wayPoints.length <= 1) {
  //     return;
  //   }
  //   final source = LatLng(wayPoints.first.latitude, wayPoints.first.longitude);
  //   final destination =
  //       LatLng(wayPoints.last.latitude, wayPoints.last.longitude);
  //   String wayPointString = "";
  //   for (int i = 1; i < wayPoints.length - 1; i++) {
  //     wayPointString += "${wayPoints[i].latitude},${wayPoints[i].longitude}";
  //     if (i != wayPoints.length - 1) {
  //       wayPointString += "|";
  //     }
  //   }
  //   PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
  //     googleApiKey: _apiKey,
  //     request: PolylineRequest(
  //       origin: PointLatLng(source.latitude, source.longitude),
  //       destination: PointLatLng(destination.latitude, destination.longitude),
  //       mode: TravelMode.driving,
  //       avoidHighways: false,
  //       avoidFerries: true,
  //       alternatives: true,
  //       avoidTolls: false,
  //       optimizeWaypoints: true,
  //       wayPoints: [PolylineWayPoint(location: wayPointString)],
  //     ),
  //   );
  //   if (result.points.isNotEmpty) {
  //     for (var point in result.points) {
  //       polylineCoordinates.add(LatLng(point.latitude, point.longitude));
  //     }
  //   }
  //   _addPolyLine();
  // }

  // void setMapPins() async {
  //   // source pin
  //
  //   TaskModel model = new TaskModel(
  //       "1",
  //       "Polyline 1",
  //       "",
  //       44.711048,
  //       65.588712,
  //       44.718929,
  //       65.543472);
  //   listofTasks.add(model);
  //
  //   TaskModel model1 = new TaskModel(
  //       "2",
  //       "Polyline 2",
  //       "",
  //       44.765871,
  //       65.548230,
  //       44.748915,
  //       65.528095);
  //   listofTasks.add(model1);
  //   Polyline polyline;
  //   List<PointLatLng> result = []
  //   if (listofTasks.isNotEmpty) {
  //     for (var one in listofTasks) {
  //       try {
  //         List<LatLng> polylineCoordinates = [];
  //         LatLng SOURCE = LatLng(one.slatitude, one.slongitude);
  //         LatLng DEST = LatLng(one.dlatitude, one.dlongitude);
  //         PolylinePoints polylinePoints = PolylinePoints();
  //
  //         _markers.add(Marker(
  //             markerId: MarkerId('sourcePin${one.taskid}'), position: SOURCE));
  //
  //         _markers.add(Marker(
  //           markerId: MarkerId('destPin${one.taskid}'),
  //           position: DEST,
  //         ));
  //
  //
  //         await polylinePoints.getRouteBetweenCoordinates(_apiKey,
  //             one.slatitude, one.slongitude, one.dlatitude, one.dlongitude);
  //         print("result>>>-----    " + result.toString());
  //         if (result.isNotEmpty) {
  //           print("result>>>>>>>>>>    " + result.toString());
  //           result.forEach((PointLatLng point) {
  //             polylineCoordinates.add(LatLng(point.latitude, point.longitude));
  //           });
  //         }
  //
  //         polyline = Polyline(
  //             polylineId: PolylineId("poly" + one.taskid),
  //             color: Color.fromARGB(204, 147, 70, 140),
  //             width: 6,
  //             points: polylineCoordinates);
  //         _polylines.add(polyline);
  //       } catch (e) {
  //         print("Ex--- $e");
  //       }
  //     }
  //   }
  // }

  // Future<void> _onDrawRoute(_DrawRoute event, Emitter<MapsState> emit) async {
  //   try {
  //     // Show loading state
  //     emit(state.copyWith(errorMessage: null));
  //     developer.log('Drawing route for ${state.waypoints.length} waypoints');
  //
  //     // Clear existing polylines first
  //     final Set<Polyline> emptyPolylines = {};
  //     emit(state.copyWith(polylines: emptyPolylines));
  //
  //     // Make sure we have waypoints
  //     if (state.waypoints.isEmpty || state.waypoints.length < 2) {
  //       developer.log('Not enough waypoints to draw route');
  //       emit(state.copyWith(
  //         errorMessage: 'Need at least 2 waypoints to draw a route',
  //         // isLoading: false,
  //       ));
  //       return;
  //     }
  //
  //     // Check API key
  //     if (_apiKey == "YOUR_GOOGLE_MAPS_API_KEY") {
  //       developer.log('Invalid API key - please replace with your actual key');
  //       emit(state.copyWith(
  //         errorMessage: 'Please set a valid Google Maps API key',
  //         // /isLoading: false,
  //       ));
  //       return;
  //     }
  //
  //     // Draw route between multiple waypoints
  //     developer.log('Calling drawRoute API');
  //     await _route.drawRoute(
  //         state.waypoints,
  //         'Route with Stops',
  //         Colors.blue,
  //         _apiKey,
  //         travelMode: TravelModes.driving
  //     );
  //
  //     developer.log('Routes received: ${_route.routes.length}');
  //
  //     // Debug all routes
  //     for (int i = 0; i < _route.routes.length; i++) {
  //       for (var route in _route.routes) {
  //         developer.log('Route $i has: ${route.points.length}');
  //       }
  //       // developer.log('Route $i has ${_route.routes[i].points.length} points');
  //     }
  //
  //     // Create a new set of polylines
  //     final Set<Polyline> newPolylines = {};
  //
  //     // Make sure we have route points before adding the polyline
  //     if (_route.routes.isNotEmpty && _route.routes.first.points.isNotEmpty) {
  //       // DIRECT APPROACH: Add polyline directly using routes points
  //       final List<LatLng> routePoints = _route.routes.first.points;
  //       developer.log('Adding polyline with ${routePoints.length} points');
  //
  //       newPolylines.add(Polyline(
  //         polylineId: const PolylineId('route'),
  //         points: routePoints,
  //         color: Colors.blue,
  //         width: 8, // Make it wider for better visibility
  //         patterns: [PatternItem.dash(20), PatternItem.gap(10)], // Make it dashed for visibility
  //       ));
  //
  //       // BACKUP APPROACH: If the above doesn't work, try a direct connection between waypoints
  //       newPolylines.add(Polyline(
  //         polylineId: const PolylineId('direct_route'),
  //         points: state.waypoints,
  //         color: Colors.red,
  //         width: 3,
  //       ));
  //
  //       // Update state with new polylines
  //       emit(state.copyWith(
  //         polylines: newPolylines,
  //         //isLoading: false,
  //       ));
  //
  //       // Calculate the bounds to fit all waypoints
  //       if (state.mapController != null) {
  //         LatLngBounds bounds = _calculateBounds(state.waypoints);
  //         state.mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  //         developer.log('Camera moved to fit route bounds');
  //       }
  //     } else {
  //       developer.log('No route points available from API');
  //       emit(state.copyWith(
  //         errorMessage: 'No route points returned from API',
  //        // isLoading: false,
  //       ));
  //     }
  //   } catch (e) {
  //     developer.log('Error drawing route: $e', error: e);
  //     emit(state.copyWith(
  //       errorMessage: 'Error drawing route: $e',
  //      // isLoading: false,
  //     ));
  //   }
  // }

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
