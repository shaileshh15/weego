import 'dart:async';
import 'dart:ui';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:parent/src/helper/polyline_extension.dart';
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

  StreamSubscription<Location>? _locationSubscription;

  //GoogleMapController? _mapController;
  PolylinePoints polylinePoints = PolylinePoints();

  TrackingBloc(
    this._startTrackingUseCase,
    this._stopTrackingUseCase,
    this._getLocationStreamUseCase,
    this._getPlannedRouteUseCase,
  ) : super(const TrackingState(isLoading: true)) {
    on<_StartTracking>(_onStartTracking);
    on<_StopTracking>(_onStopTracking);
    on<_LocationUpdated>(_onLocationUpdated);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_PlannedRouteLoaded>(_onPlannedRouteLoaded);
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

  Future<void> _onStartTracking(
      _StartTracking event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      // Start the tracking process
      await _startTrackingUseCase
          .execute(StartTrackingInput(vehicleId: event.vehicleId));
      logD(" locationSteam  started");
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
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to start tracking: ${e.toString()}',
      ));
    }
  }

  Future<void> _onStopTracking(
      _StopTracking event, Emitter<TrackingState> emit) async {
    try {
      await _stopTrackingUseCase.execute(StopTrackingInput(vehicleId: 0));
      await _locationSubscription?.cancel();
      _locationSubscription = null;
    } catch (e) {
      add(TrackingEvent.errorOccurred(
          'Error stopping tracking: ${e.toString()}'));
    }
  }

  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
    logD("location update event");
    // final updatedLocationHistory = [...state.locationHistory, event.location];
    //
    // // Calculate progress if we have a planned route
    // double progress = 0.0;
    // if (state.plannedRoute.isNotEmpty && updatedLocationHistory.isNotEmpty) {
    //   progress = _calculateProgress(
    //     updatedLocationHistory.last,
    //     state.plannedRoute,
    //   );
    // }

    // Parse location coordinates
    final latitude = double.parse(event.location.latitude);
    final longitude = double.parse(event.location.longitude);

    // Move the camera to follow the vehicle
    state.mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(latitude, longitude)),
    );
    // Update marker position with rotation for vehicle direction
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('vehicle'),
        position: LatLng(latitude, longitude),
        flat: true,
        icon: BitmapDescriptor.defaultMarker,
        anchor: const Offset(0.5, 0.5),
      ),
    };
    // // Create a new set of polylines
    // final polylines = <Polyline>{};
    //
    // // Add the planned route polyline if it exists
    // if (state.polylines.isNotEmpty) {
    //   final plannedRoutePolyline = state.polylines.firstWhereOrNull(
    //     (polyline) => polyline.polylineId.value == 'plannedRoute',
    //   );
    //   if (plannedRoutePolyline != null) {
    //     polylines.add(plannedRoutePolyline);
    //   }
    // }
    //
    // // Add the actual path polyline
    // polylines.add(
    //   Polyline(
    //     polylineId: const PolylineId('actualPath'),
    //     color: const Color(0xFF0000FF),
    //     width: 5,
    //     points: updatedLocationHistory
    //         .map((loc) =>
    //             LatLng(double.parse(loc.latitude), double.parse(loc.longitude)))
    //         .toList(),
    //   ),
    // );

    emit(state.copyWith(
      isLoading: false,
      currentLocation: event.location,
      // locationHistory: updatedLocationHistory,
      markers: markers,
     // polylines: polylines,
     //  progress: progress,
    ));

    // Update the progress
    // add(TrackingEvent.progressUpdated(progress));
  }

  void _onPlannedRouteLoaded(
    _PlannedRouteLoaded event,
    Emitter<TrackingState> emit,
  ) async {
    logD("OnPlanedRouteLoaded 1");
    final plannedRoute = await _getPlannedRouteUseCase
        .execute(GetPlannedRouteInput(vehicleId: event.vehicleId));
    logD("OnPlanedRouteLoaded 2");
// Calculate the bounds to fit all waypoints
    List<LatLng> waypoints = plannedRoute.plannedRoute.map((loc) {
      return LatLng(
        double.parse(loc.latitude),
        double.parse(loc.longitude),
      );
    }).toList();
    logD("OnPlanedRouteLoaded 3");
    if (state.mapController != null) {
      LatLngBounds bounds = _calculateBounds(waypoints);
      state.mapController!
          .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
    logD("OnPlanedRouteLoaded 4");
    Map<PolylineId, Polyline> polyline =
        await PolylineUtils(polylinePoints).getPolylineWithWaypoints(
      apiKey: GoogleConstant.googleApiKey2,
      wayPoints: waypoints
          .map((loc) =>
              LatLng(loc.latitude, loc.longitude))
          .toList(),
      color: const Color(0xFF9C0505),
      width: 5,
    );
    logD("OnPlanedRouteLoaded 5");
    emit(state.copyWith(
      isLoading: false,
      plannedRoute: plannedRoute.plannedRoute,
      polylines: Set<Polyline>.of(polyline.values),
    ));
    add(TrackingEvent.startTracking(event.vehicleId));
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
