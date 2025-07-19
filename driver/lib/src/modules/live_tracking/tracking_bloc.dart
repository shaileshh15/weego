import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:driver/src/helper/polyline_extension.dart';
import 'package:driver/src/services/navigation_instruction_service.dart';
import 'package:shared/shared.dart';

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@Injectable()
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> with LogMixin {
  final StartTrackingUseCase _startTrackingUseCase;
  final StopTrackingUseCase _stopTrackingUseCase;
  final GetStopsUseCase _getStopsUseCase;
  final StartTripUseCase _startTripUseCase;
  final EndTripUseCase _endTripUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetDeviceLocationStreamUseCase _getDeviceLocationStreamUseCase;
  final NavigationInstructionService _navigationService;

  late final ExceptionMessageMapper exceptionMessageMapper;

  // Resource management
  StreamSubscription<Location?>? _locationSubscription;
  StreamSubscription<Location?>? _positionStreamSubscription;
  StreamSubscription<AppLifecycleState>? _lifecycleSubscription;
  PolylinePoints polylinePoints = PolylinePoints();
  Map<MarkerId, Marker> _markers = {};
  Timer? _animationTimer;
  Timer? _predictionTimer;

  // Custom marker icons
  BitmapDescriptor? _vehicleIcon;
  BitmapDescriptor? _stopIcon;
  BitmapDescriptor? _schoolIcon;

  // Location prediction
  Location? _previousLocation;
  DateTime? _previousLocationTime;
  Location? _predictedLocation;

  // Store route points for navigation
  List<LatLng> _routePoints = [];
  NavigationInstruction? _currentNavInstruction;

  // Route data caching
  final Map<String, Set<Polyline>> _cachedRoutePolylines = {};
  final Map<String, DateTime> _cacheExpiry = {};

  // Track the original route and when rerouting is needed
  bool _needsRerouting = false;
  double _lastRerouteDistance = 0;
  DateTime? _lastRerouteTime;
  final double _rerouteThresholdDistance = 50.0; // meters
  final Duration _rerouteMinInterval = Duration(seconds: 10);

  // Map styling
  static const String _mapStyle = '''
  [
    {
      "featureType": "poi",
      "elementType": "labels",
      "stylers": [
        { "visibility": "off" }
      ]
    },
    {
      "featureType": "transit",
      "elementType": "labels",
      "stylers": [
        { "visibility": "off" }
      ]
    }
  ]
''';

  TrackingBloc(
    this._startTrackingUseCase,
    this._stopTrackingUseCase,
    this._startTripUseCase,
    this._endTripUseCase,
    this._getStopsUseCase,
    this._getDeviceLocationStreamUseCase,
    this._getCurrentLocationUseCase,
    this._navigationService, // Inject the navigation service
  ) : super(const TrackingState()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    // Register event handlers
    on<_Initial>(_initializeResources);
    on<_StartTracking>(_onStartTracking);
    on<_StopTracking>(_onStopTracking);
    on<_LocationUpdated>(_onLocationUpdated);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_FetchTripDetail>(_fetchTripDetails);
    on<_ErrorOccurred>(_onErrorOccurred);
    on<_MapControllerCreated>(_onMapControllerCreated);
    on<_ToggleDirectionMode>(_onToggleDirectionMode);
    on<_SocketStatusChanged>(_onSocketStatusChanged);
    on<_RecalculateRoute>(_onRecalculateRoute);
    on<_ArrivedAtStop>(_onArrivedAtStop);
    on<_ToggleStudentPickup>(_onToggleStudentPickup);
    on<_ToggleStopDetails>(_onToggleStopDetails);
    on<_CompleteStop>(_onCompleteStop);
    on<_ToggleNavigationPanel>(_onToggleNavigationPanel);
    on<_UpdateNavigationInstruction>(_onUpdateNavigationInstruction);

    // Start prediction timer
    //_startPredictionTimer();
  }

  // Resource initialization
  void _initializeResources(_Initial event, Emitter<TrackingState> emit) async {
    try {
      await getPermission();
      _vehicleIcon = await _createVehicleMarkerBitmap();
      // Pre-load custom marker icons
      add(TrackingEvent.fetchTripDetail(event.tripeId));
      // await _loadCustomMarkers();
      logD("Custom markers loaded successfully");
    } catch (e) {
      logE("Error loading custom markers: $e");
    }
  }

  Future<void> _loadCustomMarkers() async {
    try {
      // Load custom vehicle marker for better visibility
      final ImageConfiguration imageConfig =
          ImageConfiguration(devicePixelRatio: 2.5);

      _vehicleIcon = await BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueViolet);

      // Load custom stop marker
      _stopIcon = await BitmapDescriptor.fromAssetImage(
        imageConfig,
        'assets/images/stop_marker.png',
      );

      // Load school marker
      _schoolIcon = await BitmapDescriptor.fromAssetImage(
        imageConfig,
        'assets/images/school_marker.png',
      );
    } catch (e) {
      logE("Error loading custom markers: $e, using default markers instead");
      // Fallback to default markers if custom ones fail to load
    }
  }

  Future<BitmapDescriptor> _createVehicleMarkerBitmap() async {
    final PictureRecorder pictureRecorder = PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Size size = const Size(160, 160);

    // Draw blue circle background
    final Paint circlePaint = Paint()..color = Colors.blue;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width / 2, circlePaint);

    // Draw white navigation arrow
    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path();
    // Apple Maps style arrow pointing upward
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

  // Lifecycle management
  // void _setupLifecycleListener() {
  //   _lifecycleSubscription = WidgetsBinding.instance.appLifecycleState.listen((state) {
  //     final wasInForeground = _isInForeground;
  //     _isInForeground = state == AppLifecycleState.resumed;
  //
  //     if (_isInForeground != wasInForeground) {
  //       if (_isInForeground) {
  //         logD("App moved to foreground - adjusting to high frequency updates");
  //         _adjustLocationUpdateFrequency(true);
  //         _refreshMapIfNeeded();
  //       } else {
  //         logD("App moved to background - adjusting to low frequency updates");
  //         _adjustLocationUpdateFrequency(false);
  //       }
  //     }
  //   });
  // }

  // Adaptive location update frequency based on app state
  void _adjustLocationUpdateFrequency(
      bool highFrequency, int tripeId, Emitter<TrackingState> emit) {
    // Cancel existing subscription
    _positionStreamSubscription?.cancel();
    // Use the use case to create a new stream with the adjusted settings
    _positionStreamSubscription = _getDeviceLocationStreamUseCase
        .execute(GetDeviceLocationStreamInput(tripId: tripeId))
        .listen((location) {
      if (location != null) {
        add(TrackingEvent.locationUpdated(location));
      }
    }, onError: (error) {
      logE("Location stream error: $error");
      add(TrackingEvent.errorOccurred("Location error: $error"));
    });
  }

  // Convert Position to Location
  // Location _positionToLocation(Position position) {
  //   return Location(
  //     latitude: position.latitude.toString(),
  //     longitude: position.longitude.toString(),
  //     speed: position.speed.toString(),
  //     heading: position.heading.toString(),
  //     timestamp: position.timestamp?.millisecondsSinceEpoch.toString() ??
  //         DateTime.now().millisecondsSinceEpoch.toString(),
  //   );
  // }

  // Enhanced map controller initialization
  void _onMapControllerCreated(
      _MapControllerCreated event, Emitter<TrackingState> emit) {
    try {
      // Apply map styling for better performance and look
      event.controller.setMapStyle(_mapStyle);

      // Store the controller reference for later use
      emit(state.copyWith(mapController: event.controller));

      // Fetch trip details once controller is ready
      //add(TrackingEvent.fetchTripDetail(event.tripId));
    } catch (e) {
      logE("Error setting up map controller: $e");
      add(TrackingEvent.errorOccurred("Map initialization error: $e"));
    }
  }

  // Toggle between tracking and navigation modes
  void _onToggleDirectionMode(
      _ToggleDirectionMode event, Emitter<TrackingState> emit) {
    emit(state.copyWith(directionMode: !state.directionMode));

    // Update camera position based on new mode
    _updateCameraForCurrentMode();
  }

  // Update camera view based on current tracking mode
  void _updateCameraForCurrentMode() {
    if (state.mapController != null && state.currentLocation != null) {
      try {
        final latitude = state.currentLocation!.latitude;
        final longitude = state.currentLocation!.longitude;
        double heading = 0;

        if (state.currentLocation!.heading.isNotEmpty) {
          heading = double.tryParse(state.currentLocation!.heading) ?? 0;
        }

        state.mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(latitude, longitude),
              zoom: 17.0,
              bearing: state.directionMode ? heading : 0,
              tilt: state.directionMode ? 45.0 : 0,
            ),
          ),
        );
      } catch (e) {
        logE("Error updating camera: $e");
      }
    }
  }

  // Start location prediction for smoother updates
  // void _startPredictionTimer() {
  //   _predictionTimer?.cancel();
  //   _predictionTimer =
  //       Timer.periodic(const Duration(milliseconds: 250), (timer) {
  //     if (state.directionMode &&
  //         _previousLocation != null &&
  //         state.currentLocation != null) {
  //       final predicted = _predictNextLocation();
  //       if (predicted != null) {
  //         _predictedLocation = predicted;
  //         _updateMarkerWithPrediction(predicted);
  //       }
  //     }
  //   });
  // }

  // Predict next location based on current movement vector
  // Location? _predictNextLocation() {
  //   if (_previousLocation == null || state.currentLocation == null) {
  //     return null;
  //   }
  //
  //   final prevLat = double.tryParse(_previousLocation!.latitude);
  //   final prevLng = double.tryParse(_previousLocation!.longitude);
  //   final currLat = double.tryParse(state.currentLocation!.latitude);
  //   final currLng = double.tryParse(state.currentLocation!.longitude);
  //
  //   if (prevLat == null ||
  //       prevLng == null ||
  //       currLat == null ||
  //       currLng == null) {
  //     return null;
  //   }
  //
  //   // Calculate movement vector
  //   final latDelta = currLat - prevLat;
  //   final lngDelta = currLng - prevLng;
  //
  //   // Calculate time differential
  //   final prevTime = _previousLocationTime ?? DateTime.now();
  //   final currTime = DateTime.now();
  //   final timeDiffSeconds = currTime.difference(prevTime).inMilliseconds / 1000;
  //
  //   if (timeDiffSeconds <= 0) {
  //     return null;
  //   }
  //
  //   // Calculate speed components
  //   final latSpeed = latDelta / timeDiffSeconds;
  //   final lngSpeed = lngDelta / timeDiffSeconds;
  //
  //   // Predict location in 0.5 seconds (prediction window)
  //   final predictedLat = currLat + (latSpeed * 0.5);
  //   final predictedLng = currLng + (lngSpeed * 0.5);
  //
  //   // Create a new Location object with predicted coordinates
  //   final predictedLocation = Location(
  //     latitude: predictedLat.toString(),
  //     longitude: predictedLng.toString(),
  //     speed: state.currentLocation!.speed,
  //     heading: state.currentLocation!.heading,
  //     timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
  //   );
  //
  //   return predictedLocation;
  // }

  // Update marker with predicted location
  // void _updateMarkerWithPrediction(Location predictedLocation) {
  //   try {
  //     final latitude = double.parse(predictedLocation.latitude);
  //     final longitude = double.parse(predictedLocation.longitude);
  //     double heading = 0;
  //
  //     if (predictedLocation.heading.isNotEmpty) {
  //       heading = double.tryParse(predictedLocation.heading) ?? 0;
  //     }
  //
  //     // Find the vehicle marker and update it
  //     final vehicleMarker = _markers[const MarkerId('vehicle')];
  //     if (vehicleMarker != null) {
  //       final updatedMarker = vehicleMarker.copyWith(
  //         positionParam: LatLng(latitude, longitude),
  //         rotationParam: heading,
  //       );
  //
  //       _markers[const MarkerId('vehicle')] = updatedMarker;
  //
  //       // Update the markers in state
  //       emit(state.copyWith(markers: Set.from(_markers.values)));
  //     }
  //   } catch (e) {
  //     logE("Error updating marker with prediction: $e");
  //   }
  // }

  // Handle socket status changes
  void _onSocketStatusChanged(
    _SocketStatusChanged event,
    Emitter<TrackingState> emit,
  ) {
    emit(state.copyWith(socketStatus: event.status));
  }

  // Get clustered markers for better map performance
  // Future<Set<Marker>> _getClusteredMarkers(RideDetail routes) async {
  //   // If zoom level is high enough, show all markers
  //   if (state.mapController != null) {
  //     try {
  //       final zoom = await state.mapController!.getZoomLevel();
  //       if (zoom > 13.0) {
  //         return _getAllMarkers(routes);
  //       }
  //     } catch (e) {
  //       logE("Error getting zoom level: $e");
  //     }
  //   }
  //
  //   return _getReducedMarkerSet(routes);
  // }

  // Create all markers without clustering
  Set<Marker> _getAllMarkers(RideDetail routes) {
    final Set<Marker> markers = {};
    logD(
        "Start and end markers: ${routes.startLatitude}, ${routes.startLongitude}, ${routes.endLatitude}, ${routes.endLongitude}");
    // Add start marker
    // markers.add(Marker(
    //   markerId: const MarkerId('start'),
    //   position: LatLng(
    //     double.parse(routes.startLatitude ?? "0"),
    //     double.parse(routes.startLongitude ?? "0"),
    //   ),
    //   infoWindow: const InfoWindow(title: 'Start Point'),
    //   icon: _schoolIcon ??
    //       BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    // ));

    // Add stop markers
    for (var stop in routes.stops) {
      markers.add(Marker(
        markerId: MarkerId('stop_${stop.id}'),
        position: LatLng(
          stop.latitude,
          stop.longitude,
        ),
        infoWindow: InfoWindow(title: stop.name ?? 'Stop ${stop.id}'),
        icon: _stopIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ));
    }

    // Add end marker
    markers.add(Marker(
      markerId: const MarkerId('end'),
      position: LatLng(
        (routes.endLatitude as double?) ?? 0.0,
        (routes.endLongitude as double?) ?? 0.0,
      ),
      infoWindow: const InfoWindow(title: 'End Point'),
      icon: _schoolIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    ));

    return markers;
  }

  // // Create clustered markers for better map performance
  // Set<Marker> _getReducedMarkerSet(RideDetail routes) {
  //   // Group stops by approximate regions
  //   Map<String, List<dynamic>> regionGroups = {};
  //
  //   for (var stop in routes.stops) {
  //     final lat = double.parse(stop.latitude);
  //     final lng = double.parse(stop.longitude);
  //     // Create a grid cell key (low precision lat/lng for grouping)
  //     final regionKey = "${(lat * 10).floor() / 10},${(lng * 10).floor() / 10}";
  //
  //     if (!regionGroups.containsKey(regionKey)) {
  //       regionGroups[regionKey] = [];
  //     }
  //     regionGroups[regionKey]!.add(stop);
  //   }
  //
  //   // Create one marker per region with count
  //   final Set<Marker> markers = {};
  //
  //   // Add start marker
  //   markers.add(Marker(
  //     markerId: const MarkerId('start'),
  //     position: LatLng(
  //       double.parse(routes.startLatitude ?? "0"),
  //       double.parse(routes.startLongitude ?? "0"),
  //     ),
  //     infoWindow: const InfoWindow(title: 'Start Point'),
  //     icon: _schoolIcon ??
  //         BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
  //   ));
  //
  //   // Add clustered region markers
  //   regionGroups.forEach((key, stops) {
  //     if (stops.isNotEmpty) {
  //       // Use center of first stop as the position
  //       final position = LatLng(
  //         double.parse(stops.first.latitude),
  //         double.parse(stops.first.longitude),
  //       );
  //
  //       markers.add(Marker(
  //         markerId: MarkerId('cluster_$key'),
  //         position: position,
  //         infoWindow: InfoWindow(title: '${stops.length} stops'),
  //         icon:
  //             BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
  //       ));
  //     }
  //   });
  //
  //   // Add end marker
  //   markers.add(Marker(
  //     markerId: const MarkerId('end'),
  //     position: LatLng(
  //       double.parse(routes.endLatitude ?? "0"),
  //       double.parse(routes.endLongitude ?? "0"),
  //     ),
  //     infoWindow: const InfoWindow(title: 'End Point'),
  //     icon: _schoolIcon ??
  //         BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
  //   ));
  //
  //   return markers;
  // }

  // Fetch trip details with enhanced caching
  Future<void> _fetchTripDetails(
      _FetchTripDetail event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      // Get stops for the trip
      final stopsResult =
          await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));
      // Prepare list of LatLng for polyline
      List<LatLng> waypoints = await generateWayPoints(stopsResult);

      // Get polyline for the route with caching
      final polylines = await _getCachedPolyline(waypoints);
      // Get markers for the map
      final markers = _getAllMarkers(stopsResult.rideDetail);

      // Get current location to find nearest stop
      final currentLocation = await _getCurrentLocation();

      // Find nearest stop
      final nearestStopInfo = _findNearestStop(
        stopsResult.rideDetail.stops,
        currentLocation.latitude,
        currentLocation.longitude,
        currentLocation.speed,
      );
      logD("Emit the state with nearest stop: $nearestStopInfo");
      final nextStop = nearestStopInfo?.$1;
      final studentsAtStop = stopsResult.rideDetail.students.where((student) {
        return student.tripStop?.id == nextStop?.id;
      }).toList();
      // Update state with all the info
      emit(state.copyWith(
        isLoading: false,
        error: null,
        rideDetail: stopsResult.rideDetail,
        polylines: polylines.values.toSet(),
        markers: markers,
        currentLocation: currentLocation,
        allStops: stopsResult.rideDetail.stops,
        nextStop: nextStop,
        nextTurnInstruction: nearestStopInfo?.$2,
        estimatedTimeOfArrival: nearestStopInfo?.$3,
        distanceToDestination: nearestStopInfo?.$4,
        estimatedArrivalTime: _updateEstimatedArrivalTime(nearestStopInfo?.$3),
        locationHistory: [currentLocation],
        allStudents: stopsResult.rideDetail.students,
        studentsAtCurrentStop: studentsAtStop,
      ));

      // Fit map to show the entire route
      if (state.mapController != null && waypoints.isNotEmpty) {
        final bounds = _calculateBounds(waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }

      // add(TrackingEvent.startTracking(
      //     event.tripeId, stopsResult.rideDetail.status));
    } catch (e) {
      logE("Error fetching trip details: $e");
      emit(state.copyWith(
        isLoading: false,
        error: "Failed to load trip details: $e",
      ));
    }
  }

  Future<List<LatLng>> generateWayPoints(GetStopsOutput stopsResult) async {
     final List<LatLng> waypoints = [];
    // Add start point if available
    if (stopsResult.rideDetail.startLatitude != null &&
        stopsResult.rideDetail.startLongitude != null) {
      final location = await _getCurrentLocation();
      waypoints.add(LatLng(
        location.latitude,
        location.longitude,
      ));
    }
    // Add all stop points
    for (var stop in stopsResult.rideDetail.stops) {
      waypoints.add(LatLng(
        stop.latitude,
        stop.longitude,
      ));
    }
    // Add end point if available
    if (stopsResult.rideDetail.endLatitude != null &&
        stopsResult.rideDetail.endLongitude != null) {
      waypoints.add(LatLng(
        (stopsResult.rideDetail.endLatitude as double?) ?? 0.0,
        (stopsResult.rideDetail.endLongitude as double?) ?? 0.0,
      ));
    }
    return waypoints;
  }

  // void updateCameraBasedOnRoute(LatLng currentLocation,) {
  //   // Find closest point on route
  //   int closestIndex = findClosestPointIndex(currentLocation, polylinePoints);
  //
  //   if (closestIndex < polylinePoints.length - 1) {
  //     // Get direction from current point to next point on route
  //     LatLng nextRoutePoint = polylinePoints[closestIndex + 1];
  //     double bearing = calculateBearing(currentLocation, nextRoutePoint);
  //
  //     // Update camera
  //     state.mapController?.animateCamera(
  //       CameraUpdate.newCameraPosition(
  //         CameraPosition(
  //           target: currentLocation,
  //           zoom: 18.0,
  //           bearing: bearing,
  //           tilt: 60.0,
  //         ),
  //       ),
  //     );
  //   }
  // }

  // Cache polylines for better performance
  Future<Map<PolylineId, Polyline>> _getCachedPolyline(
      List<LatLng> waypoints) async {
    // Create a cache key based on waypoints
    final String cacheKey =
        waypoints.map((wp) => "${wp.latitude},${wp.longitude}").join("|");

    // Check if we have a valid cache entry
    final DateTime now = DateTime.now();
    if (_cachedRoutePolylines.containsKey(cacheKey) &&
        _cacheExpiry.containsKey(cacheKey) &&
        _cacheExpiry[cacheKey]!.isAfter(now)) {
      // Return cached polylines if not expired
      logD("Using cached polyline");
      return Map.fromEntries(
        _cachedRoutePolylines[cacheKey]!.map(
          (polyline) => MapEntry(polyline.polylineId, polyline),
        ),
      );
    }

    // Otherwise, calculate new polylines
    logD("Generating new polyline");
    final polylines = await getPolyline(waypoints);

    // Store route points for navigation
    _routePoints = [];
    for (final polyline in polylines.values) {
      _routePoints.addAll(polyline.points);
    }

    // Cache the result with 1-hour expiry
    _cachedRoutePolylines[cacheKey] = Set.from(polylines.values);
    _cacheExpiry[cacheKey] = now.add(const Duration(hours: 1));

    return polylines;
  }

  // Add missing helper methods
  String _calculateDistanceToNextStop(Location currentLocation) {
    if (state.nextStop == null) return "Unknown";

    try {
      final currentLat = currentLocation.latitude;
      final currentLng = currentLocation.longitude;
      final stopLat = state.nextStop!.latitude;
      final stopLng = state.nextStop!.longitude;

      final distance = _calculateDistance(currentLat, currentLng, stopLat, stopLng);

      if (distance < 1.0) {
        return "${(distance * 1000).round()} m";
      } else {
        return "${distance.toStringAsFixed(1)} km";
      }
    } catch (e) {
      logE("Error calculating distance to next stop: $e");
      return "Unknown";
    }
  }

  int _calculateETA(Location currentLocation) {
    if (state.nextStop == null) return 0;

    try {
      final currentLat = currentLocation.latitude;
      final currentLng = currentLocation.longitude;
      final stopLat = state.nextStop!.latitude;
      final stopLng = state.nextStop!.longitude;

      final distance = _calculateDistance(currentLat, currentLng, stopLat, stopLng);
      final speed = double.tryParse(currentLocation.speed) ?? 30; // Default 30 km/h
      final effectiveSpeed = speed < 5 ? 30 : speed; // Use 30 km/h if nearly stopped

      // Calculate time in minutes
      final timeInMinutes = (distance * 60) / effectiveSpeed;
      return timeInMinutes.round();
    } catch (e) {
      logE("Error calculating ETA: $e");
      return 0;
    }
  }

  String? _updateEstimatedArrivalTime(String? etaMinutes) {
    if (etaMinutes == null) return null;

    try {
      final minutes = int.tryParse(etaMinutes.replaceAll(' min', '')) ?? 0;
      return _calculateArrivalTime(minutes);
    } catch (e) {
      logE("Error updating estimated arrival time: $e");
      return null;
    }
  }

  LatLngBounds _calculateBounds(List<LatLng> points) {
    if (points.isEmpty) {
      return LatLngBounds(
        southwest: const LatLng(0, 0),
        northeast: const LatLng(0, 0),
      );
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  double _calculateBearing(LatLng point1, LatLng point2) {
    final lat1Rad = point1.latitude * math.pi / 180;
    final lat2Rad = point2.latitude * math.pi / 180;
    final deltaLngRad = (point2.longitude - point1.longitude) * math.pi / 180;

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371.0; // Earth's radius in kilometers
    final lat1Rad = lat1 * math.pi / 180;
    final lat2Rad = lat2 * math.pi / 180;
    final deltaLatRad = (lat2 - lat1) * math.pi / 180;
    final deltaLngRad = (lng2 - lng1) * math.pi / 180;

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  // Add missing error handler
  void _onErrorOccurred(_ErrorOccurred event, Emitter<TrackingState> emit) {
    emit(state.copyWith(error: event.message, isLoading: false));
  }

  void _onProgressUpdated(_ProgressUpdated event, Emitter<TrackingState> emit) {
    emit(state.copyWith(progress: event.progress));
  }

  // Find nearest stop with sophisticated algorithm
  // Returns (closestStop, nextTurnInstruction, estimatedTime, distanceString, bearing)
  (Stop?, String?, String?, String?, double?)? _findNearestStop(
    List<Stop> stops,
    double latitude,
    double longitude,
    String speedStr
  ) {
    if (stops.isEmpty) {
      return null;
    }

    final currentLat = latitude;
    final currentLng = longitude;

    // Sort stops by their route position
    final sortedStops = [...stops];
    sortedStops.sort((a, b) {
      return (a.position ?? 0).compareTo(b.position ?? 0);
    });
    logD("sorted stops $sortedStops");

    // The closest one is the next stop
    final closestStop = sortedStops.first;
    final closestDistance = _calculateDistance(
        currentLat,
        currentLng,
        closestStop.latitude,
        closestStop.longitude);

    // Calculate realistic arrival estimates
    String? estimatedTime;
    String? distanceString;

    // Format distance
    double distanceInKm = closestDistance;
    distanceString = distanceInKm < 1.0
        ? '${(distanceInKm * 1000).round()} m'
        : '${distanceInKm.toStringAsFixed(1)} km';

    // Calculate time based on current speed or average speed
    double speed = double.tryParse(speedStr) ?? 30; // Default to 30 km/h
    if (speed < 5) speed = 30; // If nearly stopped, use average speed

    // Apply traffic adjustment based on time of day
    final hour = DateTime.now().hour;
    double trafficFactor = 1.0;

    // Simple traffic factor - rush hours increase estimated time
    if ((hour >= 7 && hour <= 9) || (hour >= 16 && hour <= 19)) {
      trafficFactor = 1.3; // 30% longer during rush hours
    } else if (hour >= 22 || hour <= 5) {
      trafficFactor = 0.9; // 10% shorter during night
    }

    // Calculate time in minutes with traffic factor
    double timeInMinutes = (distanceInKm * 60) / speed * trafficFactor;

    // Format the ETA
    if (timeInMinutes < 1.0) {
      estimatedTime = "Less than a minute";
    } else if (timeInMinutes < 60) {
      estimatedTime = "${timeInMinutes.round()} min";
    } else {
      final hours = (timeInMinutes / 60).floor();
      final minutes = (timeInMinutes % 60).round();
      estimatedTime = "$hours h ${minutes > 0 ? '$minutes min' : ''}";
    }

    // Generate basic turn instruction when approaching a stop
    String? nextTurnInstruction;
    if (closestDistance < 0.2) {
      // If within 200m of the stop
      nextTurnInstruction = 'Approaching ${closestStop.name ?? 'stop'}';
    }

    double bearing = _calculateBearing(
      LatLng(currentLat, currentLng),
      LatLng(
        closestStop.latitude,
        closestStop.longitude,
      ),
    );

    return (
      closestStop,
      nextTurnInstruction,
      estimatedTime,
      distanceString,
      bearing
    );
  }

  // Calculate arrival time based on current time plus minutes
  String _calculateArrivalTime(int minutesFromNow) {
    final now = DateTime.now();
    final arrivalTime = now.add(Duration(minutes: minutesFromNow));

    // Format to hour:minute am/pm
    final hour =
        arrivalTime.hour > 12 ? arrivalTime.hour - 12 : arrivalTime.hour;
    final hourStr = hour == 0 ? "12" : hour.toString();
    final minute = arrivalTime.minute.toString().padLeft(2, '0');
    final period = arrivalTime.hour < 12 ? 'AM' : 'PM';

    return "$hourStr:$minute $period";
  }

  // Get current device location with better error handling
  Future<Location> _getCurrentLocation() async {
    final result = await runAsyncCatching<Location>(action: () async {
      // Use the use case to get the current location
      final locationResult = await _getCurrentLocationUseCase.execute(
        GetCurrentLocationInput(),
      );
      logD("current location  $locationResult");
      return locationResult.location;
    });
    logD("current location  $result");
    return switch (result) {
      Success(data: final data) => data,
      Failure(exception: final exception) => handleError(exception)
    };
  }

  Location handleError(AppException exception) {
    logE("Error occurred: ${exception.toString()}");
    add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(exception)));
    return Location(
      speed: "0",
      heading: "0",
      timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  // Create markers for map display with custom icons
  Set<Marker> getMarkers(RideDetail routes) {
    return _getAllMarkers(routes);
  }

  // Get polyline for route with proper styling
  Future<Map<PolylineId, Polyline>> getPolyline(List<LatLng> waypoints) async {
    return await PolylineUtils(polylinePoints).getPolylineWithWaypoints(
      apiKey: GoogleConstant.googleApiKey2,
      wayPoints: waypoints,
      color: Colors.black,
      width: 7,
    );
  }

  // Enhanced location update handling with proper navigation instructions
  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
    try {
      // Only keep a reasonable number of location history points
      final List<Location> updatedHistory = [
        ...state.locationHistory,
        event.location
      ];
      if (updatedHistory.length > 10) {
        updatedHistory.removeAt(0);
      }

      // Get current position from location
      final latitude = event.location.latitude;
      final longitude = event.location.longitude;
      final LatLng position = LatLng(latitude, longitude);

      // Extract heading
      double heading = 0;
      if (event.location.heading.isNotEmpty) {
        heading = double.tryParse(event.location.heading) ?? 0;
      }

      // Generate proper navigation instructions using the navigation service
      NavigationInstruction? navInstruction;
      if (state.allStops != null && state.allStops!.isNotEmpty && _routePoints.isNotEmpty) {
        navInstruction = _navigationService.generateInstruction(
          currentLocation: event.location,
          stops: state.allStops!,
          routePoints: _routePoints,
          currentBearing: heading,
        );
        _currentNavInstruction = navInstruction;
      }

      // Check if arrived at a stop
      if (state.nextStop != null && !state.isAtStop) {
        final stopLat = state.nextStop!.latitude;
        final stopLng = state.nextStop!.longitude;
        final distanceToStop = _calculateDistance(latitude, longitude, stopLat, stopLng);

        // If within 50 meters of the stop, consider arrived
        if (distanceToStop < 0.05) {
          add(TrackingEvent.arrivedAtStop(state.nextStop!));
        }
      }

      // Update the vehicle marker
      final Set<Marker> updatedMarkers = Set<Marker>.from(state.markers);
      updatedMarkers.removeWhere((marker) => marker.markerId == const MarkerId('vehicle'));
      updatedMarkers.add(Marker(
        markerId: const MarkerId('vehicle'),
        position: position,
        icon: _vehicleIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        rotation: heading,
        anchor: const Offset(0.5, 0.5),
        flat: true,
        zIndex: 2,
      ));

      // Use navigation instruction or fallback to basic instruction
      final instruction = navInstruction?.instruction ?? _getDetailedNavigationInstruction(event.location);
      final distance = _calculateDistanceToNextStop(event.location);
      final eta = _calculateETA(event.location);
      final arrivalTime = _calculateArrivalTime(eta);

      // Update state with navigation instructions
      emit(state.copyWith(
        currentLocation: event.location,
        locationHistory: updatedHistory,
        markers: updatedMarkers,
        nextTurnInstruction: instruction,
        distanceToDestination: distance,
        estimatedTimeOfArrival: "${eta} min",
        estimatedArrivalTime: arrivalTime,
        // Add navigation instruction details
        currentInstruction: navInstruction?.instruction,
        distanceToNextTurn: navInstruction?.distance,
        showNavigationPanel: state.directionMode && navInstruction != null,
      ));

      // Update camera if in navigation mode
      if (state.directionMode && state.mapController != null) {
        state.mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: position,
              zoom: 19,
              tilt: 45.0,
              bearing: heading,
            ),
          ),
        );
      }

      // Update predictions for next frame
      _previousLocation = event.location;
      _previousLocationTime = DateTime.now();
    } catch (e) {
      logE("Error updating location: $e");
    }
  }

  // Enhanced turn-by-turn navigation
  String _getDetailedNavigationInstruction(Location currentLocation) {
    if (state.nextStop == null) return "Continue on route";

    try {
      final currentLatLng = LatLng(
        currentLocation.latitude,
        currentLocation.longitude,
      );

      final nextStopLatLng = LatLng(
        state.nextStop!.latitude,
        state.nextStop!.longitude,
      );

      double bearing = _calculateBearing(currentLatLng, nextStopLatLng);
      double distance = _calculateDistance(
        currentLatLng.latitude,
        currentLatLng.longitude,
        nextStopLatLng.latitude,
        nextStopLatLng.longitude,
      );

      // More detailed distance-based instructions
      if (distance < 0.02) {
        // Less than 20 meters
        return "Arriving at ${state.nextStop!.name ?? 'stop'}";
      } else if (distance < 0.05) {
        // Less than 50 meters
        return "Approaching ${state.nextStop!.name ?? 'stop'}";
      } else if (distance < 0.1) {
        // Less than 100 meters
        String direction = _getDetailedBearingDirection(bearing);
        return "In ${(distance * 1000).round()}m, $direction";
      } else if (distance < 0.5) {
        // Less than 500 meters
        String direction = _getDetailedBearingDirection(bearing);
        return "$direction in ${(distance * 1000).round()}m to ${state.nextStop!.name ?? 'stop'}";
      } else {
        String direction = _getDetailedBearingDirection(bearing);
        return "$direction for ${distance.toStringAsFixed(1)}km to ${state.nextStop!.name ?? 'stop'}";
      }
    } catch (e) {
      logE("Error generating navigation instruction: $e");
      return "Continue to next stop";
    }
  }

  String _getDetailedBearingDirection(double bearing) {
    if (bearing >= 350 || bearing < 10) {
      return "Continue straight";
    } else if (bearing >= 10 && bearing < 35) {
      return "Turn slight right";
    } else if (bearing >= 35 && bearing < 55) {
      return "Turn right";
    } else if (bearing >= 55 && bearing < 125) {
      return "Turn sharp right";
    } else if (bearing >= 125 && bearing < 235) {
      return "Make U-turn";
    } else if (bearing >= 235 && bearing < 305) {
      return "Turn sharp left";
    } else if (bearing >= 305 && bearing < 325) {
      return "Turn left";
    } else {
      return "Turn slight left";
    }
  }

  // Stub methods for missing handlers
  void _onStartTracking(_StartTracking event, Emitter<TrackingState> emit) {
    // Implement start tracking logic
    emit(state.copyWith(socketStatus: WebSocketStatus.connecting));
  }

  void _onStopTracking(_StopTracking event, Emitter<TrackingState> emit) {
    // Implement stop tracking logic
    emit(state.copyWith(socketStatus: WebSocketStatus.disconnected));
  }

  void _onRecalculateRoute(_RecalculateRoute event, Emitter<TrackingState> emit) {
    // Implement route recalculation logic
  }

  void _onArrivedAtStop(_ArrivedAtStop event, Emitter<TrackingState> emit) {
    // Handle arriving at stop
    final studentsAtStop = state.allStudents.where((student) {
      return student.tripStop?.id == event.stop.id;
    }).toList();

    emit(state.copyWith(
      currentStop: event.stop,
      studentsAtCurrentStop: studentsAtStop,
      isAtStop: true,
    ));
  }

  void _onToggleStudentPickup(_ToggleStudentPickup event, Emitter<TrackingState> emit) {
    // Handle student pickup toggle
    final updatedStudents = state.studentsAtCurrentStop.map((student) {
      if (student.student?.id == event.student.student?.id) {
        return student.copyWith(isPickedUp: !(student.isPickedUp ?? false));
      }
      return student;
    }).toList();

    emit(state.copyWith(studentsAtCurrentStop: updatedStudents));
  }

  void _onToggleStopDetails(_ToggleStopDetails event, Emitter<TrackingState> emit) {
    emit(state.copyWith(showStopDetails: !state.showStopDetails));
  }

  void _onCompleteStop(_CompleteStop event, Emitter<TrackingState> emit) {
    final updatedCompletedStops = [...state.completedStops, event.stop];
    emit(state.copyWith(
      completedStops: updatedCompletedStops,
      isAtStop: false,
      currentStop: null,
    ));
  }

  void _onToggleNavigationPanel(_ToggleNavigationPanel event, Emitter<TrackingState> emit) {
    emit(state.copyWith(showNavigationPanel: !state.showNavigationPanel));
  }

  void _onUpdateNavigationInstruction(_UpdateNavigationInstruction event, Emitter<TrackingState> emit) {
    emit(state.copyWith(
      currentInstruction: event.instruction,
      distanceToNextTurn: event.distance,
      nextRoadName: event.roadName,
    ));
  }

  // Clean up all resources properly
  void _disposeResources() async {
    _animationTimer?.cancel();
    _predictionTimer?.cancel();
    _lifecycleSubscription?.cancel();
    await _positionStreamSubscription?.cancel();
    await _locationSubscription?.cancel();
    _positionStreamSubscription = null;
    _locationSubscription = null;
    _markers.clear();
    _cachedRoutePolylines.clear();
    _cacheExpiry.clear();
  }

  // Override close to ensure all resources are released
  @override
  Future<void> close() {
    _disposeResources();
    return super.close();
  }
}
