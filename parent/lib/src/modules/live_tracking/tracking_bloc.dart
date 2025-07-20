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
import 'package:flutter/services.dart' show rootBundle, ByteData;

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@injectable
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
      _webSocketSubscription = _getRemoteLocationStreamUseCase
          .execute(GetRemoteLocationStreamInput())
          .listen(
        (location) {
          if (location != null) {
            add(TrackingEvent.locationUpdated(location));
          }
        },
        onError: (error) {
          add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(error)));
          add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
        },
      );
    } on AppException catch (e) {
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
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
    } on AppException catch (e, _) {
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
    }
  }

  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) async {
    final latitude = event.location.latitude;
    final longitude = event.location.longitude;
    if (latitude != 0.0 && longitude != 0.0) {
      // Move the camera to follow the vehicle
      state.mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(latitude, longitude)),
        duration: const Duration(milliseconds: 500),
      );
      // Update existing markers and add vehicle marker
      final existingMarkers = Set<Marker>.from(state.markers);
      
      // Remove old vehicle marker if exists
      existingMarkers.removeWhere((marker) => marker.markerId.value == 'vehicle');
      
      // Create enhanced vehicle marker
      final vehicleMarker = Marker(
        markerId: const MarkerId('vehicle'),
        position: LatLng(latitude, longitude),
        flat: true,
        icon: await _createVehicleMarkerBitmap(
          heading: double.tryParse(event.location.heading) ?? 0.0,
          isMoving: (double.tryParse(event.location.speed ?? '0') ?? 0.0) > 1.0,
          speed: double.tryParse(event.location.speed ?? '0') ?? 0.0,
        ),
        anchor: const Offset(0.5, 0.5),
        infoWindow: InfoWindow(
          title: "Vehicle",
          snippet: "Speed: ${event.location.speed} km/h",
        ),
      );
      
      existingMarkers.add(vehicleMarker);
      final markers = existingMarkers;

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
    final ride =
        await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));
// Calculate the bounds to fit all waypoints
    List<LatLng> waypoints = ride.rideDetail.stops.map((loc) {
      return LatLng(
        loc.latitude,
        loc.longitude,
      );
    }).toList();
    List<Location> locations = ride.rideDetail.stops
        .map(
          (loc) => Location(
            latitude: loc.latitude,
            longitude: loc.longitude,
          ),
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
    Set<Marker> markers = await getMarkers(ride.rideDetail);
    emit(state.copyWith(
      isLoading: false,
      plannedRoute: locations,
      markers: markers,
      polylines: Set<Polyline>.of(polyline.values),
      ride: ride.rideDetail,
    ));
  }

  Future<Set<Marker>> getMarkers(RideDetail routes) async {
    final Set<Marker> markers = {};
    
    // Add start marker
    markers.add(
      Marker(
        markerId: const MarkerId('start'),
        position: LatLng(
          double.parse(routes.startLatitude ?? "0"),
          double.parse(routes.startLongitude ?? "0"),
        ),
        icon: await createStopMarkerBitmap('S', Colors.green, size: 100),
        infoWindow: const InfoWindow(title: 'Start Point'),
      ),
    );
    
    // Add stop markers with enhanced styling
    for (int i = 0; i < routes.stops.length; i++) {
      final stop = routes.stops[i];
      // Determine stop status - for parent app, we'll use a different logic
      // You can customize this based on your business logic
      final isCompleted = false; // Parent can't determine completion status
      final isCurrentStop = false; // Parent can't determine current stop
      
      Color markerColor;
      if (isCompleted) {
        markerColor = Colors.green; // Completed
      } else if (isCurrentStop) {
        markerColor = Colors.blue; // Current
      } else {
        markerColor = Colors.orange; // Pending/Not started
      }
      
      markers.add(
        Marker(
          markerId: MarkerId('stop_${stop.id}'),
          position: LatLng(stop.latitude, stop.longitude),
          icon: await createStopMarkerBitmap('${i + 1}', markerColor, size: 120),
          infoWindow: InfoWindow(
            title: stop.name.isNotEmpty ? stop.name : 'Stop ${i + 1}',
            snippet: '${stop.studentsCount} students',
          ),
        ),
      );
    }
    
    // Add end marker
    markers.add(
      Marker(
        markerId: const MarkerId('end'),
        position: LatLng(
          double.parse(routes.endLatitude ?? "0"),
          double.parse(routes.endLongitude ?? "0"),
        ),
        icon: await createStopMarkerBitmap('E', Colors.red, size: 100),
        infoWindow: const InfoWindow(title: 'End Point'),
      ),
    );
    
    return markers;
  }

  Future<BitmapDescriptor> createStopMarkerBitmap(
      String text, Color color,
      {int size = 80}) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    
    final double radius = size / 2;
    final double shadowOffset = 3.0;
    final double borderWidth = 3.0;

    // Draw shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      Offset(radius + shadowOffset, radius + shadowOffset), 
      radius, 
      shadowPaint
    );

    // Draw white border
    final Paint borderPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);

    // Draw main circle (smaller to show border)
    final Paint circlePaint = Paint()..color = color;
    canvas.drawCircle(
      Offset(radius, radius), 
      radius - borderWidth, 
      circlePaint
    );

    // Draw number
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: radius * 0.7,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        radius - textPainter.width / 2,
        radius - textPainter.height / 2,
      ),
    );

    final image = await recorder.endRecording().toImage(size, size);
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(pngBytes);
  }

  Future<BitmapDescriptor> _createVehicleMarkerBitmap({
    double heading = 0.0,
    bool isMoving = false,
    double speed = 0.0,
  }) async {
    const double markerSize = 120.0;

    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    const Size size = Size(markerSize, markerSize);

    // Draw blue circle background
    final Paint circlePaint = Paint()..color = Colors.blue;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width / 2, circlePaint);

    // Draw white navigation arrow
    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path();
    // Arrow pointing upward
    path.moveTo(size.width * 0.5, size.height * 0.2); // Top point
    path.lineTo(size.width * 0.3, size.height * 0.7); // Bottom left
    path.lineTo(size.width * 0.5, size.height * 0.6); // Bottom middle indent
    path.lineTo(size.width * 0.7, size.height * 0.7); // Bottom right
    path.close();

    canvas.drawPath(path, arrowPaint);

    // Convert to image
    final img = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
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
        currentLocation.latitude,
        currentLocation.longitude,
        plannedRoute[i].latitude,
        plannedRoute[i].longitude,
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
        status: [Status.scheduled, Status.started],
        perPage: 10,
        page: 1,
      ));

      final child = children.children.firstWhereOrNull(
          (element) => element.trip?.id == event.tripId);
      logD("child ${child?.trip?.id}");
      if (child == null) {
        // if (!emit.isDone) {
        //   emit(TripState.empty('No trip scheduled found.'));
        // }
      } else {
        // final result = await _getRideUseCase
        //     .execute(GetRideInput(rideId: event.tripId ?? 0));
        if (!emit.isDone) {
          emit(state.copyWith(child: child, isLoading: false));
        }
      }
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
