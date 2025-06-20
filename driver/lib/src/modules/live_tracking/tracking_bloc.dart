import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:driver/src/helper/polyline_extension.dart';
import 'package:shared/shared.dart';

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@injectable
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> with LogMixin {
  final StartTrackingUseCase _startTrackingUseCase;
  final StopTrackingUseCase _stopTrackingUseCase;

  // final GetLocationStreamUseCase _getLocationStreamUseCase;
  // final GetRideUseCase _getTripUseCase;
  final GetStopsUseCase _getStopsUseCase;
  final StartTripUseCase _startTripUseCase;
  final EndTripUseCase _endTripUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;

  // Add this to the constructor parameters
  final GetDeviceLocationStreamUseCase _getDeviceLocationStreamUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  StreamSubscription<Location?>? _locationSubscription;
  StreamSubscription<Location?>? _positionStreamSubscription;

  PolylinePoints polylinePoints = PolylinePoints();

  TrackingBloc(
    this._startTrackingUseCase,
    this._stopTrackingUseCase,
    this._startTripUseCase,
    this._endTripUseCase,
    this._getStopsUseCase,
    this._getDeviceLocationStreamUseCase,
    this._getCurrentLocationUseCase,
  ) : super(const TrackingState()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<_StartTracking>(_onStartTracking);
    on<_StopTracking>(_onStopTracking);
    on<_LocationUpdated>(_onLocationUpdated);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_FetchTripDetail>(_fetchTripDetails);
    // on<_PlannedRouteLoaded>(_onPlannedRouteLoaded);
    on<_ErrorOccurred>(_onErrorOccurred);
    on<_MapControllerCreated>(_onMapControllerCreated);
    on<_ToggleDirectionMode>(_onToggleDirectionMode);
    on<_SocketStatusChanged>(_onSocketStatusChanged);
  }

// Add handler for the new event
  void _onMapControllerCreated(
    _MapControllerCreated event,
    Emitter<TrackingState> emit,
  ) {
    emit(state.copyWith(mapController: event.controller));
    add(TrackingEvent.fetchTripDetail(event.tripId));
  }

  void _onToggleDirectionMode(
      _ToggleDirectionMode event, Emitter<TrackingState> emit) {
    emit(state.copyWith(directionMode: !state.directionMode));
  }

  Future<void> _fetchTripDetails(
    _FetchTripDetail event,
    Emitter<TrackingState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final routes =
          await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));
      add(TrackingEvent.startTracking(event.tripId, routes.rideDetail.status));
      // Calculate the bounds to fit all waypoints
      List<LatLng> waypoints = routes.rideDetail.stops.map((loc) {
        return LatLng(
          double.parse(loc.latitude),
          double.parse(loc.longitude),
        );
      }).toList();
      waypoints.insert(
          0,
          LatLng(double.parse(routes.rideDetail.startLatitude ?? ""),
              double.parse(routes.rideDetail.startLongitude ?? "")));
      waypoints.add(LatLng(double.parse(routes.rideDetail.endLatitude ?? ""),
          double.parse(routes.rideDetail.endLongitude ?? "")));

      Map<PolylineId, Polyline> polyline = await getPolyline(waypoints);
      logD("Polyline ${polyline.values}");

      if (state.mapController != null) {
        LatLngBounds bounds = _calculateBounds(waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }
      logD("bounds ");
      Set<Marker> markers = getMarkers(routes.rideDetail);

      polyline.values.map((e) => logD(" latlong ${e.points.toString()}"));

      // Convert stop data to Stop objects for UI
      List<Stop> allStops = routes.rideDetail.stops.map((stopData) {
        return Stop(
          id: stopData.id,
          name: "Stop ${stopData.id}",
          address: "Students: ${stopData.studentsCount}",
          latitude: stopData.latitude,
          longitude: stopData.longitude,
        );
      }).toList();

      // Add school as final destination
      allStops.add(Stop(
        id: allStops.length + 1,
        name: "School",
        address: routes.rideDetail.route?.name ?? "Final Destination",
        latitude: routes.rideDetail.endLatitude ?? "",
        longitude: routes.rideDetail.endLongitude ?? "",
      ));

      // Determine next stop (first stop by default)
      Stop nextStop = allStops.first;

      // Mock ETA data (in a real app, this would come from the API)
      String estimatedTimeOfArrival = "${allStops.length * 8} min";
      String estimatedArrivalTime = _calculateArrivalTime(allStops.length * 8);
      String distanceToDestination = "${allStops.length * 1.5} km";

      emit(state.copyWith(
        markers: markers,
        polylines: Set<Polyline>.of(polyline.values),
        isLoading: false,
        allStops: allStops,
        nextStop: nextStop,
        currentLocation: await _getCurrentLocation(),
        estimatedTimeOfArrival: estimatedTimeOfArrival,
        estimatedArrivalTime: estimatedArrivalTime,
        distanceToDestination: distanceToDestination,
      ));
      await _positionStreamSubscription?.cancel();

// Replace the direct Geolocator usage with the use case
      _positionStreamSubscription = _getDeviceLocationStreamUseCase
          .execute(GetDeviceLocationStreamInput())
          .listen((location) {
        logD("location updated");
        if (location != null) {
          // Emit the location update event
          logD("Location updated: ${location.latitude}, ${location.longitude}");
          add(TrackingEvent.locationUpdated(location));
        }
      }, onError: (error) {
        logE("Error in position stream: $error");
        add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(error)));
      });
    } on AppException catch (error, _) {
      emit(state.copyWith(error: exceptionMessageMapper.map(error)));
    }
  }

// Helper method to calculate arrival time
  String _calculateArrivalTime(int minutesFromNow) {
    final now = DateTime.now();
    final arrivalTime = now.add(Duration(minutes: minutesFromNow));
    return "${arrivalTime.hour}:${arrivalTime.minute.toString().padLeft(2, '0')} ${arrivalTime.hour < 12 ? 'am' : 'pm'}";
  }

  Future<Location> _getCurrentLocation() async {
    // Request permission first
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }
    final output =
        await _getCurrentLocationUseCase.execute(GetCurrentLocationInput());
    return output.location;
  }

  Set<Marker> getMarkers(RideDetail routes) {
    final Set<Marker> markers = {};
    // add start and end markers
    markers.add(
      Marker(
        markerId: const MarkerId('start'),
        position: LatLng(
          double.parse(routes.startLatitude ?? ""),
          double.parse(routes.startLongitude ?? ""),
        ),
        infoWindow: const InfoWindow(title: 'Start Point'),
      ),
    );
    for (var stop in routes.stops) {
      markers.add(
        Marker(
          markerId: MarkerId(stop.id.toString()),
          position: LatLng(
            double.parse(stop.latitude),
            double.parse(stop.longitude),
          ),
          infoWindow: InfoWindow(
            title: 'Stop ${stop.id}',
            snippet: 'Students Count: ${stop.studentsCount}',
          ),
        ),
      );
    }
    markers.add(
      Marker(
        markerId: const MarkerId('end'),
        position: LatLng(
          double.parse(routes.endLatitude ?? ""),
          double.parse(routes.endLongitude ?? ""),
        ),
        infoWindow: const InfoWindow(title: 'End Point'),
      ),
    );
    return markers;
  }

  Future<Map<PolylineId, Polyline>> getPolyline(List<LatLng> waypoints) async {
    return await PolylineUtils(polylinePoints).getPolylineWithWaypoints(
      apiKey: GoogleConstant.googleApiKey2,
      wayPoints: waypoints,
      color: Color.fromRGBO(20, 156, 254, 1),
      width: 7,
    );
  }

  Future<void> _onStartTracking(
      _StartTracking event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(socketStatus: WebSocketStatus.connecting));

    try {
      if (event.tripStatus != "started") {
        Location location = await _getCurrentLocation();
        await _startTripUseCase.execute(
            StartTripInput(tripId: event.tripeId, startLocation: location));
      }
      // Start the tracking process
      await _startTrackingUseCase
          .execute(StartTrackingInput(vehicleId: event.tripeId));
      emit(state.copyWith(socketStatus: WebSocketStatus.connected));
    } on AppException catch (e) {
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
      add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
    }
  }

  // Add handler for the WebSocket status event
  void _onSocketStatusChanged(
    _SocketStatusChanged event,
    Emitter<TrackingState> emit,
  ) {
    emit(state.copyWith(socketStatus: event.status));
  }

  Future<void> _onStopTracking(
      _StopTracking event, Emitter<TrackingState> emit) async {
    try {
      if (event.tripStatus == "started") {
        //Location location = await _getCurrentLocation();
       // await _endTripUseCase.execute(
        //    EndTripInput(tripId: event.tripeId, endLocation: location));
      }
      await _stopTrackingUseCase
          .execute(StopTrackingInput(tripId: event.tripeId));
      _disposeResources();
      emit(state.copyWith(socketStatus: WebSocketStatus.disconnected));
      // await _stopTrackingUseCase.execute(StopTrackingInput(vehicleId: 0));
      // await _locationSubscription?.cancel();
      // _locationSubscription = null;
    } on AppException catch (e) {
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
    }
  }

  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
    try {
      // Parse location coordinates
      final latitude = double.parse(event.location.latitude);
      final longitude = double.parse(event.location.longitude);

      // Calculate heading/bearing for marker rotation
      double heading = 0;
      if (event.location.heading.isNotEmpty) {
        heading = double.tryParse(event.location.heading) ?? 0;
      }

      // Create a new set of markers based on existing ones
      final existingMarkers = Set<Marker>.from(state.markers);

      // Remove the old vehicle marker
      existingMarkers.removeWhere(
        (marker) => marker.markerId.value == 'vehicle',
      );

      // Add the new vehicle marker with rotation
      existingMarkers.add(Marker(
        markerId: const MarkerId('vehicle'),
        position: LatLng(latitude, longitude),
        flat: true,
        rotation: heading,
        // Rotate marker according to heading
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        anchor: const Offset(0.5, 0.5),
        // Add smooth animation
        consumeTapEvents: true,
      ));
      logD("Market  ${existingMarkers.length}");
      // Animate camera to follow the vehicle
      if (state.mapController != null) {
        state.mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(latitude, longitude),
              zoom: 19.0, // Good zoom level for tracking
              bearing: heading, // Rotate map to match vehicle direction
            ),
          ),
        );
      }

      // Update actual path polyline if needed
      final Set<Polyline> updatedPolylines =
          Set<Polyline>.from(state.polylines);

      // Add the location to the history
      final updatedLocationHistory = [...state.locationHistory, event.location];

      // Create the actual path polyline if there are enough points
      if (updatedLocationHistory.length > 1) {
        // Check if actual path already exists
        Polyline? actualPathPolyline;
        for (var polyline in updatedPolylines) {
          if (polyline.polylineId.value == 'actualPath') {
            actualPathPolyline = polyline;
            break;
          }
        }

        // Remove existing actual path polyline
        if (actualPathPolyline != null) {
          updatedPolylines.remove(actualPathPolyline);
        }

        // Add updated actual path polyline
        updatedPolylines.add(
          Polyline(
            polylineId: const PolylineId('actualPath'),
            color: const Color(0xFF00A3FF), // Blue color for actual path
            width: 5,
            points: updatedLocationHistory
                .map((loc) => LatLng(
                    double.parse(loc.latitude), double.parse(loc.longitude)))
                .toList(),
          ),
        );
      }

      // Calculate progress if needed
      // double progress = state.progress;
      // if (state.polylines.isNotEmpty && updatedLocationHistory.isNotEmpty) {
      //   progress = _calculateProgress(
      //     event.location,
      //     state.plannedRoute,
      //   );
      // }
      // Calculate which stop is next based on current location
      if (state.allStops != null && state.allStops!.isNotEmpty) {
        final currentLat = double.parse(event.location.latitude);
        final currentLng = double.parse(event.location.longitude);

        // Find closest stop that hasn't been passed yet
        Stop? closestStop;
        double closestDistance = double.infinity;

        for (var stop in state.allStops!) {
          final stopLat = double.parse(stop.latitude);
          final stopLng = double.parse(stop.longitude);

          final distance =
              _calculateDistance(currentLat, currentLng, stopLat, stopLng);

          if (distance < closestDistance) {
            closestDistance = distance;
            closestStop = stop;
          }
        }

        // Generate a fake turn instruction
        List<String> possibleInstructions = [
          'Turn left',
          'Turn right',
          'Continue straight',
          'Take the roundabout',
        ];

        final random = Random();
        String nextTurnInstruction =
            possibleInstructions[random.nextInt(possibleInstructions.length)];

        // Update state with next stop info
        emit(state.copyWith(
          // Existing fields being updated
          currentLocation: event.location,
          locationHistory: updatedLocationHistory,
          markers: existingMarkers,
          polylines: updatedPolylines,
          isLoading: false,
          // New fields for navigation
          nextStop: closestStop,
          nextTurnInstruction: nextTurnInstruction,
        ));
      } else {
        // Emit without stop info if not available
        emit(state.copyWith(
          currentLocation: event.location,
          // Other existing fields
        ));
      }
    } on AppException catch (e) {
      logE('Error updating location on UI: $e');
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
    }

    //   // Update the state
    //   emit(state.copyWith(
    //     currentLocation: event.location,
    //     locationHistory: updatedLocationHistory,
    //     markers: existingMarkers,
    //     polylines: updatedPolylines,
    //     // progress: progress,
    //     isLoading: false,
    //   ));
    //
    //   logD('Location updated: $latitude, $longitude, heading: $heading');
    // } catch (e) {
    //   logE('Error updating location on UI: $e');
    //   add(TrackingEvent.errorOccurred(
    //       'Error updating location: ${e.toString()}'));
    // }
  }

  // void _onPlannedRouteLoaded(
  //   _PlannedRouteLoaded event,
  //   Emitter<TrackingState> emit,
  // ) async {
  //   Map<PolylineId, Polyline> polyline =
  //       await PolylineUtils(polylinePoints).getPolylineWithWaypoints(
  //     apiKey: GoogleConstant.googleApiKey2,
  //     wayPoints: event.route
  //         .map((loc) =>
  //             LatLng(double.parse(loc.latitude), double.parse(loc.longitude)))
  //         .toList(),
  //     color: const Color(0xFF9C0505),
  //     width: 5,
  //   );
  //   emit(state.copyWith(
  //     // plannedRoute: event.route,
  //     polylines: Set<Polyline>.of(polyline.values),
  //   ));
  // }

  // Add this method to properly dispose resources
  void _disposeResources() async {
    // Cancel location subscription
    await _positionStreamSubscription?.cancel();
    await _locationSubscription?.cancel();
    _positionStreamSubscription = null;
    _locationSubscription = null;
  }

  void _onProgressUpdated(
    _ProgressUpdated event,
    Emitter<TrackingState> emit,
  ) {
    emit(state.copyWith(progress: event.progress));
  }

  void _onErrorOccurred(
    _ErrorOccurred event,
    Emitter<TrackingState> emit,
  ) {
    logE(event.message);
    emit(state.copyWith(isLoading: false, error: event.message));
  }

  double _calculateProgress(
      Location currentLocation, List<Location> plannedRoute) {
    if (plannedRoute.isEmpty) return 0.0;

    // Find the closest point in the route to the current location
    int closestPointIndex = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < plannedRoute.length; i++) {
      final double distance = _calculateDistance(
        double.parse(currentLocation.latitude),
        double.parse(currentLocation.longitude),
        double.parse(plannedRoute[i].latitude),
        double.parse(plannedRoute[i].longitude),
      );

      if (distance < minDistance) {
        minDistance = distance;
        closestPointIndex = i;
      }
    }

    // Calculate progress as percentage of route completed
    return closestPointIndex / (plannedRoute.length - 1);
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    // Simple euclidean distance for demonstration
    // In a real app, use haversine formula for accurate distances
    return ((lat1 - lat2) * (lat1 - lat2) + (lon1 - lon2) * (lon1 - lon2));
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _stopTrackingUseCase.execute(StopTrackingInput(tripId: 0));
    return super.close();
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
}

class Stop {
  final int id;
  final String? name;
  final String? address;
  final String latitude;
  final String longitude;

  const Stop({
    required this.id,
    this.name,
    this.address,
    required this.latitude,
    required this.longitude,
  });
}
