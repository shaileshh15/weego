import 'dart:async';
import 'dart:ui';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:injectable/injectable.dart';
import 'package:driver/src/helper/polyline_extension.dart';
import 'package:shared/shared.dart';

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@Injectable()
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> with LogMixin {
  final StartTrackingUseCase _startTrackingUseCase;
  final StopTrackingUseCase _stopTrackingUseCase;
  final GetLocationStreamUseCase _getLocationStreamUseCase;
  final GetPlannedRouteUseCase _getPlannedRouteUseCase;
  final GetRideUseCase _getTripUseCase;
  final GetStopsUseCase _getStopsUseCase;

  StreamSubscription<Location>? _locationSubscription;
  StreamSubscription<Position>? _positionStreamSubscription;

  //GoogleMapController? _mapController;
  PolylinePoints polylinePoints = PolylinePoints();
  final LocationSettings _locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  //Location currentLocation = LocationData.fromMap({});

  TrackingBloc(
    this._startTrackingUseCase,
    this._stopTrackingUseCase,
    this._getLocationStreamUseCase,
    this._getPlannedRouteUseCase,
    this._getTripUseCase,
    this._getStopsUseCase,
  ) : super(const TrackingState()) {
    on<_StartTracking>(_onStartTracking);
    on<_StopTracking>(_onStopTracking);
    on<_LocationUpdated>(_onLocationUpdated);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_FetchTripDetail>(_fetchTripDetails);
    // on<_PlannedRouteLoaded>(_onPlannedRouteLoaded);
    on<_ErrorOccurred>(_onErrorOccurred);
    on<_MapControllerCreated>(_onMapControllerCreated);
  }

// Add handler for the new event
  void _onMapControllerCreated(
    _MapControllerCreated event,
    Emitter<TrackingState> emit,
  ) {
    emit(state.copyWith(mapController: event.controller));
  }

  _fetchTripDetails(
    _FetchTripDetail event,
    Emitter<TrackingState> emit,
  ) async {
    try {
      //final tripDetails = await _getTripUseCase.execute(GetRideInput(rideId: event.tripId));
      final routes =
          await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));
      // Calculate the bounds to fit all waypoints
      List<LatLng> waypoints = routes.rideRoutes.stops.map((loc) {
        return LatLng(
          double.parse(loc.latitude),
          double.parse(loc.longitude),
        );
      }).toList();
      waypoints.insert(
          0,
          LatLng(double.parse(routes.rideRoutes.startLatitude),
              double.parse(routes.rideRoutes.startLongitude)));
      waypoints.add(LatLng(double.parse(routes.rideRoutes.endLatitude),
          double.parse(routes.rideRoutes.endLongitude)));
      Location currentLocation = await _getCurrentLocation();

      Map<PolylineId, Polyline> polyline = await getPolyline(waypoints);

      if (state.mapController != null) {
        LatLngBounds bounds = _calculateBounds(waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }
      logD("bounds ");
      Set<Marker> markers = getMarkers(routes.rideRoutes);
      markers.add(Marker(
        markerId: const MarkerId('vehicle'),
        position: LatLng(
          double.parse(currentLocation.latitude),
          double.parse(currentLocation.longitude),
        ),
        flat: true,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        anchor: const Offset(0.5, 0.5),
      ));

      polyline.values.map((e) => logD(" latlong ${e.points.toString()}"));
      emit(state.copyWith(
          markers: markers, polylines: Set<Polyline>.of(polyline.values)));
      await _positionStreamSubscription?.cancel();

      // Start location stream
      _positionStreamSubscription =
          Geolocator.getPositionStream(locationSettings: _locationSettings)
              .listen((position) {
            // Handle position updates
            final updatedLocation = Location(
              latitude: position.latitude.toString(),
              longitude: position.longitude.toString(),
              heading: position.heading.toString(),
              speed: position.speed.toString(),
              timestamp: DateTime.now().toIso8601String(),
            );
            add(TrackingEvent.locationUpdated(updatedLocation));
          }, onError: (error) {
            // Handle error
            logE("Error in position stream: $error");
            add(TrackingEvent.errorOccurred('Location error: $error'));
          });


    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<Location> _getCurrentLocation() async {
    // Request permission first
    // LocationPermission permission = await Geolocator.checkPermission();
    // if (permission == LocationPermission.denied) {
    //   permission = await Geolocator.requestPermission();
    //   if (permission == LocationPermission.denied) {
    //     throw Exception('Location permissions are denied');
    //   }
    // }
    //
    // if (permission == LocationPermission.deniedForever) {
    //   throw Exception('Location permissions are permanently denied');
    // }

    // Get the current position
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    return Location(
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
      heading: position.heading.toString(),
      speed: position.speed.toString(),
      timestamp: DateTime.now().toIso8601String(),
    );
  }

  Set<Marker> getMarkers(RideRoutes routes) {
    final Set<Marker> markers = {};
    // add start and end markers
    markers.add(
      Marker(
        markerId: const MarkerId('start'),
        position: LatLng(
          double.parse(routes.startLatitude),
          double.parse(routes.startLongitude),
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
          double.parse(routes.endLatitude),
          double.parse(routes.endLongitude),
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
      color: const Color(0xFF9C0505),
      width: 5,
    );
  }

  Future<void> _onStartTracking(
      _StartTracking event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      // Start the tracking process
      await _startTrackingUseCase
          .execute(StartTrackingInput(vehicleId: event.vehicleId));

      // Get the planned route
      final plannedRoute =
          await _getTripUseCase.execute(GetRideInput(rideId: event.vehicleId));
      // add(TrackingEvent.plannedRouteLoaded(plannedRoute.ride));
      logD(" locationSteam  started");
      // Calculate the bounds to fit all waypoints
      List<LatLng> waypoints = plannedRoute.ride.stops.map((loc) {
        return LatLng(
          double.parse(loc.latitude),
          double.parse(loc.longitude),
        );
      }).toList();
      if (state.mapController != null) {
        LatLngBounds bounds = _calculateBounds(waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }
      // Subscribe to location updates
      _locationSubscription =
          _getLocationStreamUseCase.execute(GetLocationStreamInput()).listen(
        (location) {
          logD("Location update received: $location");
          add(TrackingEvent.locationUpdated(location));
        },
        onError: (error) => add(TrackingEvent.errorOccurred(error.toString())),
      );
    } catch (e) {
      add(TrackingEvent.errorOccurred(e.toString()));
      // emit(state.copyWith(
      //   isLoading: false,
      //   error: 'Failed to start tracking: ${e.toString()}',
      // ));
    }
  }

  Future<void> _onStopTracking(
      _StopTracking event, Emitter<TrackingState> emit) async {
    try {
      //await _stopTrackingUseCase.execute(StopTrackingInput(vehicleId: 0));
      //await _locationSubscription?.cancel();
      //_locationSubscription = null;
    } catch (e) {
      add(TrackingEvent.errorOccurred(
          'Error stopping tracking: ${e.toString()}'));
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
        rotation: heading, // Rotate marker according to heading
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        anchor: const Offset(0.5, 0.5),
        // Add smooth animation
        consumeTapEvents: true,
      ));

      // Animate camera to follow the vehicle
      if (state.mapController != null) {
        state.mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(latitude, longitude),
              zoom: 17.0, // Good zoom level for tracking
              bearing: heading, // Rotate map to match vehicle direction
            ),
          ),
        );
      }

      // Update actual path polyline if needed
      final Set<Polyline> updatedPolylines = Set<Polyline>.from(state.polylines);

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
                double.parse(loc.latitude),
                double.parse(loc.longitude)))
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

      // Update the state
      emit(state.copyWith(
        currentLocation: event.location,
        locationHistory: updatedLocationHistory,
        markers: existingMarkers,
        polylines: updatedPolylines,
        // progress: progress,
        isLoading: false,
      ));

      logD('Location updated: $latitude, $longitude, heading: $heading');
    } catch (e) {
      logE('Error updating location on UI: $e');
      add(TrackingEvent.errorOccurred('Error updating location: ${e.toString()}'));
    }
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
    _stopTrackingUseCase.execute(StopTrackingInput(vehicleId: 0));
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
