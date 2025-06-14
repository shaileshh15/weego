import 'dart:async';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:parent/src/helper/polyline_extension.dart';
import 'package:parent/src/resource/generated/assets.gen.dart';
import 'package:shared/shared.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle, ByteData;

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@Injectable()
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> with LogMixin {
  final StartTrackingUseCase _startTrackingUseCase;
  final StopTrackingUseCase _stopTrackingUseCase;
  // final GetLocationStreamUseCase _getLocationStreamUseCase;
  final GetRemoteLocationStreamUseCase _getRemoteLocationStreamUseCase;

  //final GetPlannedRouteUseCase _getPlannedRouteUseCase;
  final GetStopsUseCase _getStopsUseCase;

  // StreamSubscription<Location>? _locationSubscription;
  StreamSubscription<dynamic>? _webSocketSubscription;
  BitmapDescriptor? _vehicleIcon;
  final GetParentChildrenUseCase _getParentChildrenUseCase;
  final GetRideUseCase _getRideUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  //GoogleMapController? _mapController;
  PolylinePoints polylinePoints = PolylinePoints();

  TrackingBloc(
    this._startTrackingUseCase,
    this._stopTrackingUseCase,
    this._getRemoteLocationStreamUseCase,
    this._getStopsUseCase,
    this._getParentChildrenUseCase,
    this._getRideUseCase,
  ) : super(const TrackingState(isLoading: true)) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<_StartTracking>(_onStartTracking);
    on<_StopTracking>(_onStopTracking);
    on<_LocationUpdated>(_onLocationUpdated);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_PlannedRouteLoaded>(_onPlannedRouteLoaded);
    on<_ErrorOccurred>(_onErrorOccurred);
    on<_MapControllerCreated>(_onMapControllerCreated);
    on<_SocketStatusChanged>(_onSocketStatusChanged);
    on<_FetchTripDetails>(_onFetchTripDetails);
  }

// Initialize custom markers in constructor or a separate method
  Future<void> _initMarkers() async {
    try {
      // Create a bitmap descriptor from the bytes
      _vehicleIcon = await getImagesBitMapDFromAsset(
          path: Assets.images.busMarker.path, scaleFactor: 45);
    } catch (e) {
      logE("Error loading vehicle marker: $e");
      _vehicleIcon =
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    }
  }

  Future<BitmapDescriptor> getImagesBitMapDFromAsset(
      {required String path, required int scaleFactor}) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetHeight:
            (DevicePixelRatio.devicePixelRatio * scaleFactor).toInt());
    ui.FrameInfo fi = await codec.getNextFrame();
    final image = (await fi.image.toByteData(format: ui.ImageByteFormat.png));
    // if (image != null) {
    //   return BitmapDescriptor.bytes(image.buffer.asUint8List());
    // } else {
      return BitmapDescriptor.defaultMarker;
    //}
  }

// Add handler for the new event
  void _onMapControllerCreated(
    _MapControllerCreated event,
    Emitter<TrackingState> emit,
  ) async {
    await getPermission();
    await _initMarkers();
    emit(state.copyWith(mapController: event.controller));
    add(TrackingEvent.fetchTripDetails(event.tripId, event.studentId));
    add(TrackingEvent.startTracking(event.tripId));

  }

  Future<void> getPermission() async {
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
  }

  Future<void> _onStartTracking(
      _StartTracking event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(socketStatus: WebSocketStatus.connecting));

    try {
      // Start the tracking process
      await _startTrackingUseCase
          .execute(StartTrackingInput(vehicleId: event.tripId));
      emit(state.copyWith(socketStatus: WebSocketStatus.connected));
      // Clean up any existing subscriptions first
      await _webSocketSubscription?.cancel();

      // Subscribe to location updates
      _webSocketSubscription =
          _getRemoteLocationStreamUseCase.execute(GetRemoteLocationStreamInput()).listen(
        (location) {
          if (location != null) {
            add(TrackingEvent.locationUpdated(location));
          }
        },
        onError: (error) {
          add(TrackingEvent.errorOccurred(error.toString()));
          add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
        },
      );
    } catch (e) {
      add(TrackingEvent.errorOccurred(e.toString()));
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to start tracking: ${e.toString()}',
      ));
      add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
    }
  }

  // Add handler for the WebSocket status event
  void _onSocketStatusChanged(
      _SocketStatusChanged event, Emitter<TrackingState> emit) {
    emit(state.copyWith(socketStatus: event.status));
  }

  Future<void> _onStopTracking(
      _StopTracking event, Emitter<TrackingState> emit) async {
    try {
      emit(state.copyWith(socketStatus: WebSocketStatus.disconnected));
      await _stopTrackingUseCase
          .execute(StopTrackingInput(tripId: event.tripId));
      _disposeResources();
    } catch (e) {
      add(TrackingEvent.errorOccurred(
          'Error stopping tracking: ${e.toString()}'));
    }
  }

  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
    final latitude = double.parse(event.location.latitude);
    final longitude = double.parse(event.location.longitude);
    if (latitude != 0.0 && longitude != 0.0) {
      // Move the camera to follow the vehicle
      state.mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(latitude, longitude)),
        duration: const Duration(milliseconds: 500),
      );
      // Update marker position with rotation for vehicle direction
      final markers = <Marker>{
        Marker(
          markerId: const MarkerId('vehicle'),
          position: LatLng(latitude, longitude),
          flat: true,
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),  ///_vehicleIcon ??
          anchor: const Offset(0.5, 0.5),
          infoWindow: InfoWindow(
            title: "Vehicle",
            snippet: "Speed: ${event.location.speed} km/h",
          ),
        ),
      };

      emit(state.copyWith(
        isLoading: false,
        // currentLocation: event.location,
        markers: markers,
      ));
    }
  }

  void _onPlannedRouteLoaded(
    _PlannedRouteLoaded event,
    Emitter<TrackingState> emit,
  ) async {
    final routes =
        await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));
// Calculate the bounds to fit all waypoints
    List<LatLng> waypoints = routes.rideDetail.stops.map((loc) {
      return LatLng(
        double.parse(loc.latitude),
        double.parse(loc.longitude),
      );
    }).toList();
    List<Location> locations = routes.rideDetail.stops
        .map(
          (loc) => Location(latitude: loc.latitude, longitude: loc.longitude, ),
        )
        .toList();
    if (state.mapController != null) {
      LatLngBounds bounds = _calculateBounds(waypoints);
      state.mapController!
          .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    }
    Map<PolylineId, Polyline> polyline =
        await PolylineUtils(polylinePoints).getPolylineWithWaypoints(
      apiKey: GoogleConstant.googleApiKey2,
      wayPoints:
          waypoints.map((loc) => LatLng(loc.latitude, loc.longitude)).toList(),
      color: const Color(0xFF9C0505),
      width: 5,
    );
    Set<Marker> markers = getMarkers(routes.rideDetail);
    emit(state.copyWith(
      isLoading: false,
      plannedRoute: locations,
      markers: markers,
      polylines: Set<Polyline>.of(polyline.values),
    ));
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


  void _onProgressUpdated(_ProgressUpdated event, Emitter<TrackingState> emit) {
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
    _disposeResources();
    state.mapController?.dispose();
    //_stopTrackingUseCase.execute(StopTrackingInput(tripId: 0));
    return super.close();
  }

  // Add this method to properly dispose resources
  void _disposeResources() async {
    // Cancel location subscription
    await _webSocketSubscription?.cancel();
    _webSocketSubscription = null;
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

  Future<void> _onFetchTripDetails(
      _FetchTripDetails event, Emitter<TrackingState> emit) async {
    try {
      final children =
          await _getParentChildrenUseCase.execute(GetParentChildrenInput(
        status: Status.scheduled,
        perPage: 10,
        page: 1,
      ));

      final child = children.children.firstWhereOrNull(
          (element) => element.student?.id == event.studentId);
      logD("child ${child?.trip?.id}");
      // if (child == null) {
      //   if (!emit.isDone) {
      //     emit(TripState.empty('No trip scheduled found.'));
      //   }
      // } else {
      // final result = await _getRideUseCase
      //     .execute(GetRideInput(rideId: event.tripId ?? 0));
      // if (!emit.isDone) {
      //   emit(state.copyWith(child: child, ride: result.ride, isLoading: false));
      //   // }
      // }
    } on AppException catch (error, stackTrace) {
      if (!emit.isDone) {
        emit(state.copyWith(
            error: exceptionMessageMapper.map(error), isLoading: false));
        // emit(TripState.error(exceptionMessageMapper.map(error)));
      }
    }
  }
}

class DevicePixelRatio {
  static double devicePixelRatio = 1; // Default value

  // Getter
  double get getDevicePixelRatio {
    return devicePixelRatio;
  }

  // Setter
  set setDevicePixelRatio(double ratio) {
    devicePixelRatio = ratio;
  }
}
