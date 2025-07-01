import 'dart:async';
import 'dart:math';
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
import 'package:shared/shared.dart';

part 'tracking_event.dart';

part 'tracking_state.dart';

part 'tracking_bloc.freezed.dart';

@injectable
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> with LogMixin {
  final StartTrackingUseCase _startTrackingUseCase;
  final StopTrackingUseCase _stopTrackingUseCase;
  final GetStopsUseCase _getStopsUseCase;
  final StartTripUseCase _startTripUseCase;
  final EndTripUseCase _endTripUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetDeviceLocationStreamUseCase _getDeviceLocationStreamUseCase;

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

    // Start prediction timer
    //_startPredictionTimer();
  }

  // Resource initialization
  void _initializeResources( _Initial event, Emitter<TrackingState> emit) async {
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
  void _adjustLocationUpdateFrequency( bool highFrequency, int tripeId, Emitter<TrackingState> emit) {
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
  void _onMapControllerCreated(_MapControllerCreated event, Emitter<TrackingState> emit) {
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
  void _onToggleDirectionMode( _ToggleDirectionMode event, Emitter<TrackingState> emit) {
    emit(state.copyWith(directionMode: !state.directionMode));

    // Update camera position based on new mode
    _updateCameraForCurrentMode();
  }

  // Update camera view based on current tracking mode
  void _updateCameraForCurrentMode() {
    if (state.mapController != null && state.currentLocation != null) {
      try {
        final latitude = double.parse(state.currentLocation!.latitude);
        final longitude = double.parse(state.currentLocation!.longitude);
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
  void _onSocketStatusChanged( _SocketStatusChanged event, Emitter<TrackingState> emit, ) {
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

    // Add start marker
    markers.add(Marker(
      markerId: const MarkerId('start'),
      position: LatLng(
        double.parse(routes.startLatitude ?? "0"),
        double.parse(routes.startLongitude ?? "0"),
      ),
      infoWindow: const InfoWindow(title: 'Start Point'),
      icon: _schoolIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    ));

    // Add stop markers
    for (var stop in routes.stops) {
      markers.add(Marker(
        markerId: MarkerId('stop_${stop.id}'),
        position: LatLng(
          double.parse(stop.latitude),
          double.parse(stop.longitude),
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
        double.parse(routes.endLatitude ?? "0"),
        double.parse(routes.endLongitude ?? "0"),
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
  Future<void> _fetchTripDetails( _FetchTripDetail event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      // Get stops for the trip
      final stopsResult =
          await _getStopsUseCase.execute(GetStopsInput(rideId: event.tripId));

      // Create list of Stop objects
      final List<Stop> stops = stopsResult.rideDetail.stops
          .map((stop) => Stop(
                id: stop.id,
                name: stop.name,
                address: stop.address,
                latitude: stop.latitude,
                longitude: stop.longitude,
              ))
          .toList();

      // Prepare list of LatLng for polyline
      final List<LatLng> waypoints = [];
      logD("Emit tstops: $stops");
      // Add start point if available
      if (stopsResult.rideDetail.startLatitude != null &&
          stopsResult.rideDetail.startLongitude != null) {
        final location = await _getCurrentLocation();
        waypoints.add(LatLng(
          double.parse(location.latitude),
          double.parse(location.longitude),
        ));
        waypoints.add(LatLng(
          double.parse(stopsResult.rideDetail.startLatitude!),
          double.parse(stopsResult.rideDetail.startLongitude!),
        ));
      }
      logD("rideDetail stops: $stops");
      // Add all stop points
      for (var stop in stopsResult.rideDetail.stops) {
        waypoints.add(LatLng(
          double.parse(stop.latitude),
          double.parse(stop.longitude),
        ));
      }

      // Add end point if available
      if (stopsResult.rideDetail.endLatitude != null &&
          stopsResult.rideDetail.endLongitude != null) {
        waypoints.add(LatLng(
          double.parse(stopsResult.rideDetail.endLatitude!),
          double.parse(stopsResult.rideDetail.endLongitude!),
        ));
      }

      // Get polyline for the route with caching
      final polylines = await _getCachedPolyline(waypoints);
      // Get markers for the map
      final markers = _getAllMarkers(stopsResult.rideDetail);

      // Get current location to find nearest stop
      final currentLocation = await _getCurrentLocation();

      // Find nearest stop
      final nearestStopInfo = _findNearestStop(
        double.parse(currentLocation.latitude),
        double.parse(currentLocation.longitude),
        currentLocation.speed,
      );
      logD("Emit the state with nearest stop: $nearestStopInfo");
      // Update state with all the info
      emit(state.copyWith(
        isLoading: false,
        error: null,
        rideDetail: stopsResult.rideDetail,
        polylines: polylines.values.toSet(),
        markers: markers,
        currentLocation: currentLocation,
        allStops: stops,
        nextStop: nearestStopInfo?.$1,
        nextTurnInstruction: nearestStopInfo?.$2,
        estimatedTimeOfArrival: nearestStopInfo?.$3,
        distanceToDestination: nearestStopInfo?.$4,
        estimatedArrivalTime: _updateEstimatedArrivalTime(nearestStopInfo?.$3),
        locationHistory: [currentLocation],
      ));

      // Fit map to show the entire route
      if (state.mapController != null && waypoints.isNotEmpty) {
        final bounds = _calculateBounds(waypoints);
        state.mapController!
            .animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }

      // add(TrackingEvent.startTracking(
      //     event.tripId, stopsResult.rideDetail.status));
    } catch (e) {
      logE("Error fetching trip details: $e");
      emit(state.copyWith(
        isLoading: false,
        error: "Failed to load trip details: $e",
      ));
    }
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
  Future<Map<PolylineId, Polyline>> _getCachedPolyline( List<LatLng> waypoints) async {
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

    // Cache the result with 1-hour expiry
    _cachedRoutePolylines[cacheKey] = Set.from(polylines.values);
    _cacheExpiry[cacheKey] = now.add(const Duration(hours: 1));

    return polylines;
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
      latitude: "0",
      longitude: "0",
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
      color: Colors.black54,
      width: 7,
    );
  }

  // Start trip tracking with better error handling
  Future<void> _onStartTracking(  _StartTracking event, Emitter<TrackingState> emit) async {
    emit(state.copyWith(socketStatus: WebSocketStatus.connecting));

    try {
      // Start tracking service
      await _startTrackingUseCase
          .execute(StartTrackingInput(vehicleId: event.tripeId));
      // Get initial location
      final location = await _getCurrentLocation();
      // Start trip if needed
      if (state.rideDetail?.status != "started") {
        await _startTripUseCase.execute(
            StartTripInput(tripId: event.tripeId, startLocation: location));
      }

      // Start location updates
      _adjustLocationUpdateFrequency(true, event.tripeId, emit);

      // Update UI
      emit(state.copyWith(
        currentLocation: location,
        socketStatus: WebSocketStatus.connected,
        progress: 0.0,
        locationHistory: [location],
      ));

      // Add this location to the tracking event
      add(TrackingEvent.locationUpdated(location));
    } on AppException catch (e) {
      logE("AppException in startTracking: ${e.toString()}");
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
      add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
    } catch (e) {
      add(TrackingEvent.errorOccurred("Failed to start tracking: $e"));
      add(TrackingEvent.socketStatusChanged(WebSocketStatus.disconnected));
    }
  }

  // Stop trip tracking with proper cleanup
  Future<void> _onStopTracking( _StopTracking event, Emitter<TrackingState> emit) async {
    try {
      if (event.shouldEndTrip) {
        // Get initial location
        final location = await _getCurrentLocation();
        // If trip was started, end it officially
        if (state.rideDetail?.status == "started") {
          await _endTripUseCase.execute(EndTripInput(
            tripId: event.tripeId,
            endLocation: location,
          ));
        }
      }
      // Stop the tracking process
      await _stopTrackingUseCase
          .execute(StopTrackingInput(tripId: event.tripeId));

      // Clean up resources
      _disposeResources();

      // Update socket status
      emit(state.copyWith(socketStatus: WebSocketStatus.disconnected));
    } on AppException catch (e) {
      add(TrackingEvent.errorOccurred(exceptionMessageMapper.map(e)));
    } catch (e) {
      add(TrackingEvent.errorOccurred("Failed to stop tracking: $e"));
    }
  }

  // Enhanced location update handling
  // Add this function to your TrackingBloc class to get the next point on the route
  // LatLng? _getNextRoutePoint(LatLng currentPosition) {
  //   // Find the closest polyline segment to current position
  //   double minDistance = double.infinity;
  //   LatLng? nextPoint;
  //
  //   for (final polyline in state.polylines) {
  //     if (polyline.points.length < 2) continue;
  //
  //     for (int i = 0; i < polyline.points.length - 1; i++) {
  //       final LatLng p1 = polyline.points[i];
  //       final LatLng p2 = polyline.points[i + 1];
  //
  //       // Calculate distance from current position to this segment
  //       final double dist = _distanceToSegment(currentPosition, p1, p2);
  //
  //       if (dist < minDistance) {
  //         minDistance = dist;
  //         // Get the next point in the route direction
  //         double d1 = _calculateDistance(currentPosition.latitude,
  //             currentPosition.longitude, p1.latitude, p1.longitude);
  //         double d2 = _calculateDistance(currentPosition.latitude,
  //             currentPosition.longitude, p2.latitude, p2.longitude);
  //
  //         // Use the point ahead as the next point
  //         nextPoint = d1 < d2
  //             ? p2
  //             : (i + 2 < polyline.points.length ? polyline.points[i + 2] : p2);
  //       }
  //     }
  //   }
  //
  //   return nextPoint;
  // }

// Calculate distance from point to segment
  double _distanceToSegment(LatLng p, LatLng v, LatLng w) {
    final double l2 =
        _calculateDistance(v.latitude, v.longitude, w.latitude, w.longitude);

    if (l2 == 0)
      return _calculateDistance(
          p.latitude, p.longitude, v.latitude, v.longitude);

    double t = ((p.latitude - v.latitude) * (w.latitude - v.latitude) +
            (p.longitude - v.longitude) * (w.longitude - v.longitude)) /
        l2;

    t = max(0, min(1, t));

    final double projLat = v.latitude + t * (w.latitude - v.latitude);
    final double projLng = v.longitude + t * (w.longitude - v.longitude);

    return _calculateDistance(p.latitude, p.longitude, projLat, projLng);
  }

// without drawing additional route lines
  void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
    try {
      // Only keep a reasonable number of location history points
      // This prevents too many history points from being stored
      final List<Location> updatedHistory = [
        ...state.locationHistory,
        event.location
      ];
      if (updatedHistory.length > 10) {
        updatedHistory.removeAt(0);
      }

      // Store current location for prediction
      _previousLocation = _previousLocation ?? event.location;
      _previousLocationTime = _previousLocationTime ?? DateTime.now();

      // Get current position from location
      final latitude = double.parse(event.location.latitude);
      final longitude = double.parse(event.location.longitude);
      final LatLng position = LatLng(latitude, longitude);

      // Extract heading
      double heading = 0;
      if (event.location.heading.isNotEmpty) {
        heading = double.tryParse(event.location.heading) ?? 0;
      }
      // Check if we need to reroute
      _checkForRerouting(position, emit);

      // Update the vehicle marker
      final Set<Marker> updatedMarkers = Set<Marker>.from(state.markers);

      // Remove old vehicle marker if it exists
      updatedMarkers.removeWhere(
          (marker) => marker.markerId == const MarkerId('vehicle'));

      // Add updated vehicle marker
      updatedMarkers.add(Marker(
        markerId: const MarkerId('vehicle'),
        position: position,
        icon: _vehicleIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        rotation: heading,
        anchor: const Offset(0.5, 0.5),
        flat: true,
        zIndex: 2,
      ));

      // Calculate next instructions based on location
      final nextInstruction = _calculateNextInstruction(event.location);
      final distance = _calculateDistanceToNextStop(event.location);
      final eta = _calculateETA(event.location);
      final arrivalTime = _calculateArrivalTime(eta);

      // Update state with all the info
      emit(state.copyWith(
        currentLocation: event.location,
        locationHistory: updatedHistory,
        markers: updatedMarkers,
        nextTurnInstruction: nextInstruction,
        distanceToDestination: distance,
        estimatedTimeOfArrival: "${eta} min",
        estimatedArrivalTime: arrivalTime,
        // Don't update polylines here to prevent drawing the route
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

// Check if rerouting is needed based on distance from planned route
  void _checkForRerouting(LatLng currentPosition, Emitter<TrackingState> emit) {
    if (state.nextStop == null || !state.directionMode) {
      return; // No need to reroute if no next stop or not in navigation mode
    }

    try {
      // Find minimum distance to any point on the current route
      double minDistanceToRoute =
          _calculateMinimumDistanceToRoute(currentPosition);

      DateTime now = DateTime.now();
      bool timeIntervalOk = _lastRerouteTime == null ||
          now.difference(_lastRerouteTime!) > _rerouteMinInterval;

      // Reroute if distance exceeds threshold and enough time has passed since last reroute
      if (minDistanceToRoute > _rerouteThresholdDistance && timeIntervalOk) {
        logD("Vehicle is $minDistanceToRoute meters from route, rerouting...");

        // Only perform reroute if we're in navigation mode and have a next stop
        if (state.directionMode && state.nextStop != null) {
          _lastRerouteTime = now;
          _lastRerouteDistance = minDistanceToRoute;
          // Instead of directly calling _performRerouting, add a new event
          add(TrackingEvent.recalculateRoute(currentPosition));
        }
      }
    } catch (e) {
      logE("Error checking for rerouting: $e");
    }
  }

// Calculate minimum distance to any point on the current route
  double _calculateMinimumDistanceToRoute(LatLng currentPosition) {
    double minDistance = double.infinity;

    // Check each polyline segment for distance
    for (final polyline in state.polylines) {
      for (int i = 0; i < polyline.points.length - 1; i++) {
        LatLng start = polyline.points[i];
        LatLng end = polyline.points[i + 1];

        // Calculate distance from current position to this segment
        double distance = _distanceToSegment(currentPosition, start, end);
        minDistance =
            min(minDistance, distance * 1000); // Convert to meters
      }
    }

    return minDistance;
  }

// Updated _performRerouting method that properly handles async operations
  Future<void> _onRecalculateRoute(  _RecalculateRoute event, Emitter<TrackingState> emit) async {
    if (emit.isDone) {
      logE("Cannot emit, handler already completed");
      return;
    }

    emit(state.copyWith(isLoading: true));

    try {
      // Get the destination coordinates
      LatLng destination = LatLng(double.parse(state.nextStop!.latitude),
          double.parse(state.nextStop!.longitude));

      // Calculate new polylines between current position and next stop
      final polylines = await getPolyline([event.currentPosition, destination]);

      // Check if emitter is still valid before updating state

      emit(state.copyWith(
          polylines: Set.from(polylines.values),
          isLoading: false,
          toastMessage: "Route recalculated"));

      // Schedule clearing toast message using an event rather than a delayed emit
      Future.delayed(Duration(seconds: 3), () {
        add(TrackingEvent.errorOccurred(""));
      });

      logD("Route recalculated successfully");
    } catch (e) {
      add(TrackingEvent.errorOccurred(
          "Couldn't recalculate route: ${e.toString()}"));
      logE("Error recalculating route: $e");
    }
  }

// Calculate next instruction based on current location and next stop
  String _calculateNextInstruction(Location currentLocation) {
    if (state.nextStop == null || state.rideDetail == null) {
      return "Continue straight";
    }

    try {
      // Convert current location to LatLng
      final currentLatLng = LatLng(double.parse(currentLocation.latitude),
          double.parse(currentLocation.longitude));

      // Get next stop location
      final nextStopLatLng = LatLng(double.parse(state.nextStop!.latitude),
          double.parse(state.nextStop!.longitude));

      // Calculate bearing to next stop
      double bearing = _calculateBearing(currentLatLng, nextStopLatLng);
      double distance = _calculateDistance(
          currentLatLng.latitude,
          currentLatLng.longitude,
          nextStopLatLng.latitude,
          nextStopLatLng.longitude);

      // If very close to stop
      if (distance < 0.05) {
        // 50 meters
        return "Arriving at ${state.nextStop!.name}";
      } else if (distance < 0.2) {
        // 200 meters
        return "Approaching ${state.nextStop!.name}";
      }

      // Determine direction based on bearing
      if ((bearing >= 315 || bearing < 45)) {
        return "Continue straight";
      } else if (bearing >= 45 && bearing < 135) {
        return "Turn right";
      } else if (bearing >= 135 && bearing < 225) {
        return "Turn around";
      } else {
        return "Turn left";
      }
    } catch (e) {
      logE("Error calculating next instruction: $e");
      return "Continue to next stop";
    }
  }

// Calculate distance to next stop
  String _calculateDistanceToNextStop(Location currentLocation) {
    if (state.nextStop == null) return "";

    try {
      final currentLat = double.parse(currentLocation.latitude);
      final currentLng = double.parse(currentLocation.longitude);
      final nextStopLat = double.parse(state.nextStop!.latitude);
      final nextStopLng = double.parse(state.nextStop!.longitude);

      // Calculate distance in km
      double distanceInKm =
          _calculateDistance(currentLat, currentLng, nextStopLat, nextStopLng);

      // Format the distance based on its magnitude
      if (distanceInKm >= 1.0) {
        return "${distanceInKm.toStringAsFixed(1)} km";
      } else {
        // Convert to meters for distances less than 1km
        int distanceInMeters = (distanceInKm * 1000).round();
        return "$distanceInMeters m";
      }
    } catch (e) {
      logE("Error calculating distance: $e");
      return "";
    }
  }

// Calculate ETA based on distance and speed
  int _calculateETA(Location currentLocation) {
    if (state.nextStop == null) return 0;

    try {
      // Extract speed from current location (in m/s)
      double speedMps = 0;
      if (currentLocation.speed.isNotEmpty) {
        speedMps = double.tryParse(currentLocation.speed) ?? 0;
      }

      // Use minimum speed of 5 m/s (~18 km/h) for calculation to avoid extremely long ETAs
      speedMps = max(speedMps, 5);

      // Get distance to next stop in km
      final currentLat = double.parse(currentLocation.latitude);
      final currentLng = double.parse(currentLocation.longitude);
      final nextStopLat = double.parse(state.nextStop!.latitude);
      final nextStopLng = double.parse(state.nextStop!.longitude);

      double distanceInKm =
          _calculateDistance(currentLat, currentLng, nextStopLat, nextStopLng);

      // Convert distance to meters
      double distanceInMeters = distanceInKm * 1000;

      // Calculate time in seconds
      double timeInSeconds = distanceInMeters / speedMps;

      // Convert to minutes and add a small buffer
      int timeInMinutes = (timeInSeconds / 60).ceil();

      // Add traffic adjustment (about 20% longer)
      timeInMinutes = (timeInMinutes * 1.2).ceil();

      return max(1, timeInMinutes); // Minimum of 1 minute
    } catch (e) {
      logE("Error calculating ETA: $e");
      return 5; // Default to 5 minutes on error
    }
  }

  // Calculate bearing between two points (used for turn instructions)
  double _calculateBearing(LatLng from, LatLng to) {
    final double lat1 = from.latitude * pi / 180;
    final double lng1 = from.longitude * pi / 180;
    final double lat2 = to.latitude * pi / 180;
    final double lng2 = to.longitude * pi / 180;

    final double dLon = lng2 - lng1;

    final double y = sin(dLon) * cos(lat2);
    final double x = cos(lat1) * sin(lat2) -
        sin(lat1) * cos(lat2) * cos(dLon);

    double bearing = atan2(y, x) * 180 / pi;
    bearing = (bearing + 360) % 360;

    return bearing;
  }

// Enhance the location update function
//   void _onLocationUpdated(_LocationUpdated event, Emitter<TrackingState> emit) {
//     try {
//       // Store previous location for velocity calculations
//       _previousLocation = state.currentLocation;
//       _previousLocationTime = DateTime.now();
//
//       // Parse location coordinates
//       final latitude = double.parse(event.location.latitude);
//       final longitude = double.parse(event.location.longitude);
//       final currentPosition = LatLng(latitude, longitude);
//
//       // Calculate heading/bearing for marker rotation
//       double heading = 0;
//       if (event.location.heading.isNotEmpty) {
//         heading = double.tryParse(event.location.heading) ?? 0;
//       }
//
//       // Get previous marker position for animation
//       LatLng? previousPosition;
//       double? previousHeading;
//
//       if (state.markers.any((m) => m.markerId.value == 'vehicle')) {
//         final vehicleMarker = state.markers.firstWhere(
//           (marker) => marker.markerId.value == 'vehicle',
//         );
//         previousPosition = vehicleMarker.position;
//         previousHeading = vehicleMarker.rotation;
//       }
//
//       // Adjust heading to match route direction
//       LatLng? nextRoutePoint = _getNextRoutePoint(currentPosition);
//       double routeBasedHeading = heading;
//
//       if (nextRoutePoint != null) {
//         // Calculate bearing based on route direction instead of GPS heading
//         double calculatedBearing =
//             calculateBearing(currentPosition, nextRoutePoint);
//
//         // Smooth transition between headings (weighted average)
//         // If vehicle is moving, give more weight to route direction
//         double speed = double.tryParse(event.location.speed) ?? 0;
//         double routeWeight =
//             min(1.0, speed / 10.0); // Higher weight for higher speeds
//
//         if (speed > 3) {
//           // Only use route bearing when actually moving
//           routeBasedHeading =
//               heading * (1 - routeWeight) + calculatedBearing * routeWeight;
//         }
//
//         logD(
//             "GPS Heading: $heading, Route Heading: $calculatedBearing, Final: $routeBasedHeading");
//       }
//
//       // Update markers with the new heading
//       Set<Marker> updatedMarkers = _updateVehicleMarker(
//         currentPosition,
//         routeBasedHeading,
//         previousPosition,
//         previousHeading,
//       );
//
//       // Update the camera with smooth look-ahead
//       if (state.mapController != null && state.directionMode) {
//         _updateCameraSmoothly(
//             currentPosition, routeBasedHeading, nextRoutePoint);
//       }
//
//       // Update the vehicle path polyline
//       final updatedLocationHistory = [...state.locationHistory, event.location];
//       final updatedPolylines = _updatePathPolyline(updatedLocationHistory);
//
//       // Find nearest stop
//       final nearestStopInfo =
//           _findNearestStop(latitude, longitude, event.location.speed);
//
//       // Update state with all new information
//       emit(state.copyWith(
//         toastMessage:
//             "lat:- ${event.location.latitude}, long:- ${event.location.longitude}",
//         currentLocation: event.location,
//         markers: updatedMarkers,
//         polylines: updatedPolylines,
//         locationHistory: updatedLocationHistory,
//         error: null,
//         nextStop: nearestStopInfo?.$1 ?? state.nextStop,
//         nextTurnInstruction: nearestStopInfo?.$2 ?? state.nextTurnInstruction,
//         estimatedTimeOfArrival:
//             nearestStopInfo?.$3 ?? state.estimatedTimeOfArrival,
//         distanceToDestination:
//             nearestStopInfo?.$4 ?? state.distanceToDestination,
//         estimatedArrivalTime:
//             _updateEstimatedArrivalTime(nearestStopInfo?.$3) ??
//                 state.estimatedArrivalTime,
//       ));
//     } catch (e) {
//       logE('Unexpected error updating location: $e');
//       add(TrackingEvent.errorOccurred('Unexpected error: $e'));
//     }
//   }

// Enhanced smooth camera update that follows route
//   void _updateCameraSmoothly(LatLng currentPosition, double heading, LatLng? nextRoutePoint) {
//     try {
//       // Calculate look-ahead distance based on speed
//       double speed = double.tryParse(state.currentLocation?.speed ?? "0") ?? 0;
//       double lookAheadFactor =
//           min(max(speed / 10.0, 0.5), 2.0); // Adjust look-ahead based on speed
//
//       // Target position with look-ahead
//       LatLng targetPosition;
//
//       if (nextRoutePoint != null) {
//         // Calculate target position along the route
//         double routeBearing = calculateBearing(currentPosition, nextRoutePoint);
//         double lookAheadDistance =
//             0.0002 * lookAheadFactor; // Adjust based on zoom level and speed
//
//         // Calculate intermediate target that's ahead on the route
//         double targetLat = currentPosition.latitude +
//             (lookAheadDistance * cos(routeBearing * pi / 180));
//         double targetLng = currentPosition.longitude +
//             (lookAheadDistance * sin(routeBearing * pi / 180));
//
//         // Use a weighted position between current position and route-based look-ahead
//         targetPosition = LatLng(
//             currentPosition.latitude * 0.3 + targetLat * 0.7,
//             currentPosition.longitude * 0.3 + targetLng * 0.7);
//       } else {
//         // Fallback to heading-based if no route point is available
//         double lookAheadDistance = 0.0002 * lookAheadFactor;
//         double targetLat = currentPosition.latitude +
//             (lookAheadDistance * cos(heading * pi / 180));
//         double targetLng = currentPosition.longitude +
//             (lookAheadDistance * sin(heading * pi / 180));
//         targetPosition = LatLng(targetLat, targetLng);
//       }
//
//       // Adjust zoom based on speed (zoom out at higher speeds)
//       double zoom = max(16.0, 18.0 - (speed / 30.0));
//
//       // Adjust tilt for 3D effect, more tilt at higher speeds
//       double tilt = min(60.0, 30.0 + (speed / 2.0));
//
//       // Create smooth camera update
//       state.mapController!.animateCamera(
//         CameraUpdate.newCameraPosition(
//           CameraPosition(
//             target: targetPosition,
//             bearing: heading,
//             tilt: tilt,
//             zoom: zoom,
//           ),
//         ),
//       );
//     } catch (e) {
//       logE("Error updating camera smoothly: $e");
//     }
//   }

  // Calculate updated arrival time based on ETA
  String? _updateEstimatedArrivalTime(String? estimatedTime) {
    if (estimatedTime == null) return null;

    // Parse minutes from estimated time string
    final RegExp regex = RegExp(r'(\d+)\s*min');
    final match = regex.firstMatch(estimatedTime);

    if (match != null) {
      final minutes = int.tryParse(match.group(1) ?? "");
      if (minutes != null) {
        return _calculateArrivalTime(minutes);
      }
    }

    return null;
  }

  // Update camera with heading
  void updateCameraWithHeading(Location currentLocation, double bearing) {
    if (state.mapController == null) {
      return;
    }
    logD("bearing $bearing");
    // Update camera
    state.mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(double.parse(currentLocation.latitude),
              double.parse(currentLocation.longitude)),
          zoom: 18.0,
          bearing: bearing,
          tilt: 60.0, // Optional: Add tilt for 3D effect
        ),
      ),
    );
  }

  // Update vehicle marker with efficient updates
  // Set<Marker> _updateVehicleMarker(LatLng currentPosition, double heading, LatLng? previousPosition, double? previousHeading) {
  //   // If we have previous position and heading, animate the transition
  //   logD(
  //       "Updating vehicle marker at position: $currentPosition with heading: $heading previousPosition: $previousPosition previousHeading: $previousHeading");
  //   if (previousPosition != null &&
  //       previousHeading != null &&
  //       state.directionMode) {
  //     _animateMarkerToNewPosition(
  //         previousPosition, currentPosition, previousHeading, heading);
  //
  //     // Return current markers as the animation will update them asynchronously
  //     return state.markers;
  //   }
  //   logD("updating current markers");
  //   // Otherwise do a direct update
  //   Set<Marker> updatedMarkers;
  //   bool vehicleMarkerExists = state.markers.any(
  //     (marker) => marker.markerId.value == 'vehicle',
  //   );
  //
  //   if (vehicleMarkerExists) {
  //     // Replace just the vehicle marker while keeping others intact
  //     updatedMarkers = state.markers.map((marker) {
  //       if (marker.markerId.value == 'vehicle') {
  //         return marker.copyWith(
  //           positionParam: currentPosition,
  //           rotationParam: heading,
  //           iconParam: _vehicleIcon ??
  //               BitmapDescriptor.defaultMarkerWithHue(
  //                   BitmapDescriptor.hueGreen),
  //         );
  //       }
  //       return marker;
  //     }).toSet();
  //   } else {
  //     // First time adding the vehicle marker
  //     updatedMarkers = Set<Marker>.from(state.markers);
  //     updatedMarkers.add(Marker(
  //       markerId: const MarkerId('vehicle'),
  //       position: currentPosition,
  //       rotation: heading,
  //       anchor: const Offset(0.5, 0.5),
  //       icon: _vehicleIcon ??
  //           BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
  //       infoWindow: const InfoWindow(title: 'Current Location'),
  //     ));
  //   }
  //
  //   // Store the marker reference
  //   _markers[const MarkerId('vehicle')] = updatedMarkers.firstWhere(
  //     (marker) => marker.markerId.value == 'vehicle',
  //   );
  //
  //   return updatedMarkers;
  // }

  // // Update camera position with look-ahead for better navigation
  // void _updateCameraWithLookAhead( double latitude, double longitude, double heading) {
  //   try {
  //     // Calculate camera target with look-ahead offset based on heading
  //     final double lookAheadDistance = 0.0002; // Adjust based on zoom level
  //     final double lookAheadLat =
  //         latitude + (lookAheadDistance * cos(heading * pi / 180));
  //     final double lookAheadLng =
  //         longitude + (lookAheadDistance * sin(heading * pi / 180));
  //
  //     state.mapController!.animateCamera(
  //       CameraUpdate.newCameraPosition(
  //         CameraPosition(
  //           target: LatLng(lookAheadLat, lookAheadLng),
  //           bearing: heading,
  //           tilt: 45.0,
  //           zoom: 17.0,
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     logE("Error updating camera: $e");
  //   }
  // }

  double calculateBearing(LatLng start, LatLng end) {
    double lat1Rad = start.latitude * (pi / 180);
    double lat2Rad = end.latitude * (pi / 180);
    double deltaLngRad = (end.longitude - start.longitude) * (pi / 180);

    double x = sin(deltaLngRad) * cos(lat2Rad);
    double y = cos(lat1Rad) * sin(lat2Rad) -
        sin(lat1Rad) * cos(lat2Rad) * cos(deltaLngRad);

    double bearingRad = atan2(x, y);
    double bearingDeg = bearingRad * (180 / pi);

    return (bearingDeg + 360) % 360; // Normalize to 0-360
  }

  // Update path polyline more efficiently
  // Set<Polyline> _updatePathPolyline(List<Location> locationHistory) {
  //   Set<Polyline> updatedPolylines = state.polylines;
  //
  //   // Update actual path polyline if we have enough points
  //   if (locationHistory.length > 1) {
  //     // Convert location history to points for the polyline
  //     final List<LatLng> pathPoints = locationHistory
  //         .map((loc) => LatLng(
  //               double.parse(loc.latitude),
  //               double.parse(loc.longitude),
  //             ))
  //         .toList();
  //
  //     // Find and replace the existing polyline instead of removing and adding
  //     bool actualPathExists = false;
  //     updatedPolylines = state.polylines.map((polyline) {
  //       if (polyline.polylineId.value == 'actualPath') {
  //         actualPathExists = true;
  //         return polyline.copyWith(pointsParam: pathPoints);
  //       }
  //       return polyline;
  //     }).toSet();
  //
  //     // Add the polyline if it doesn't exist yet
  //     if (!actualPathExists) {
  //       updatedPolylines.add(
  //         Polyline(
  //           polylineId: const PolylineId('actualPath'),
  //           points: pathPoints,
  //           color: Colors.blue,
  //           width: 5,
  //         ),
  //       );
  //     }
  //   }
  //
  //   return updatedPolylines;
  // }

  // Find nearest stop with sophisticated algorithm
  // Returns (closestStop, nextTurnInstruction, estimatedTime, distanceString)
  (Stop?, String?, String?, String?, double?)? _findNearestStop( double latitude, double longitude, String speedStr) {
    if (state.allStops == null || state.allStops!.isEmpty) {
      return null;
    }

    final currentLat = latitude;
    final currentLng = longitude;

    // Sort stops by distance for more accurate navigation
    final sortedStops = [...state.allStops!];
    sortedStops.sort((a, b) {
      final distA = _calculateDistance(currentLat, currentLng,
          double.parse(a.latitude), double.parse(a.longitude));
      final distB = _calculateDistance(currentLat, currentLng,
          double.parse(b.latitude), double.parse(b.longitude));
      return distA.compareTo(distB);
    });

    // The closest one is the next stop
    final closestStop = sortedStops.first;
    final closestDistance = _calculateDistance(
        currentLat,
        currentLng,
        double.parse(closestStop.latitude),
        double.parse(closestStop.longitude));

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

    // Only change turn instruction when approaching a new stop
    String? nextTurnInstruction;
    if (closestDistance < 0.2) {
      // If within 200m of the stop
      List<String> approachingInstructions = [
        'Approaching stop',
        'Prepare to stop',
        'Stop ahead',
      ];
      final random = Random();
      nextTurnInstruction = approachingInstructions[
          random.nextInt(approachingInstructions.length)];
    }
    double bearing = calculateBearing(
      LatLng(currentLat, currentLng),
      LatLng(
        double.parse(closestStop.latitude),
        double.parse(closestStop.longitude),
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

  // Animate marker for smooth transitions
  // void _animateMarkerToNewPosition(LatLng startPosition, LatLng endPosition, double startHeading, double endHeading) {
  //   const animationDuration = 500; // milliseconds
  //   const fps = 60;
  //   final steps = (animationDuration / 1000 * fps).round();
  //
  //   int currentStep = 0;
  //
  //   _animationTimer?.cancel();
  //   _animationTimer =
  //       Timer.periodic(Duration(milliseconds: (1000 / fps).round()), (timer) {
  //     currentStep++;
  //
  //     if (currentStep <= steps) {
  //       final double fraction = currentStep / steps;
  //
  //       // Interpolate position
  //       final double lat = startPosition.latitude +
  //           (endPosition.latitude - startPosition.latitude) * fraction;
  //       final double lng = startPosition.longitude +
  //           (endPosition.longitude - startPosition.longitude) * fraction;
  //
  //       // Interpolate heading (handle 359° -> 0° transition correctly)
  //       double headingDiff = endHeading - startHeading;
  //       if (headingDiff > 180) headingDiff -= 360;
  //       if (headingDiff < -180) headingDiff += 360;
  //       final double heading = startHeading + headingDiff * fraction;
  //
  //       // Update marker
  //       final MarkerId markerId = const MarkerId('vehicle');
  //       final Marker? oldMarker = _markers[markerId];
  //       if (oldMarker != null) {
  //         final Marker updatedMarker = oldMarker.copyWith(
  //           positionParam: LatLng(lat, lng),
  //           rotationParam: heading,
  //         );
  //
  //         _markers[markerId] = updatedMarker;
  //
  //         // Update only the vehicle marker in the existing set
  //         final Set<Marker> updatedMarkers = state.markers.map((marker) {
  //           if (marker.markerId.value == 'vehicle') {
  //             return updatedMarker;
  //           }
  //           return marker;
  //         }).toSet();
  //
  //         // Update state with the new marker set
  //         emit(state.copyWith(markers: updatedMarkers));
  //         // Update the markers in state using emit directly
  //         // emit(state.copyWith(markers: Set.from(_markers.values)));
  //       }
  //     } else {
  //       timer.cancel();
  //     }
  //   });
  // }

  // Update progress value (0.0 - 1.0)
  void _onProgressUpdated(  _ProgressUpdated event, Emitter<TrackingState> emit) {
    emit(state.copyWith(progress: event.progress));
  }

  // Handle errors with proper logging
  void _onErrorOccurred( _ErrorOccurred event, Emitter<TrackingState> emit) {
    logE(event.message);
    emit(state.copyWith(isLoading: false, error: event.message));

    // Try to recover from map errors
    if (event.message.contains("Map")) {
      _handleMapError(event.message);
    }
  }

  // Handle map errors with recovery logic
  void _handleMapError(String message) {
    logE("Map error: $message");

    // First try to reset the map
    if (state.mapController != null) {
      try {
        // Try to recover by updating the camera
        if (state.currentLocation != null) {
          final lat = double.tryParse(state.currentLocation!.latitude);
          final lng = double.tryParse(state.currentLocation!.longitude);

          if (lat != null && lng != null) {
            state.mapController!.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: LatLng(lat, lng),
                  zoom: 15,
                ),
              ),
            );
          }
        }
      } catch (e) {
        logE("Error during map recovery: $e");
      }
    }
  }

  // // Refresh map if needed
  // void _refreshMapIfNeeded() {
  //   if (state.mapController != null && state.currentLocation != null) {
  //     try {
  //       final lat = double.tryParse(state.currentLocation!.latitude);
  //       final lng = double.tryParse(state.currentLocation!.longitude);
  //
  //       if (lat != null && lng != null) {
  //         state.mapController!
  //             .animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
  //       }
  //     } catch (e) {
  //       logE("Error refreshing map: $e");
  //     }
  //   }
  // }

  // Calculate progress of the journey
  // double _calculateProgress(
  //     Location currentLocation, List<Location> plannedRoute) {
  //   if (plannedRoute.isEmpty) return 0.0;
  //
  //   // Find the closest point in the route to the current location
  //   int closestPointIndex = 0;
  //   double minDistance = double.infinity;
  //
  //   for (int i = 0; i < plannedRoute.length; i++) {
  //     final double distance = _calculateDistance(
  //       double.parse(currentLocation.latitude),
  //       double.parse(currentLocation.longitude),
  //       double.parse(plannedRoute[i].latitude),
  //       double.parse(plannedRoute[i].longitude),
  //     );
  //
  //     if (distance < minDistance) {
  //       minDistance = distance;
  //       closestPointIndex = i;
  //     }
  //   }
  //
  //   // Calculate progress as percentage of route completed
  //   return closestPointIndex / (plannedRoute.length - 1);
  // }

  // Calculate distance between two points using Haversine formula
  double _calculateDistance( double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Radius of Earth in kilometers

    // Convert degrees to radians
    final double lat1Rad = lat1 * pi / 180;
    final double lon1Rad = lon1 * pi / 180;
    final double lat2Rad = lat2 * pi / 180;
    final double lon2Rad = lon2 * pi / 180;

    // Calculate differences
    final double dLat = lat2Rad - lat1Rad;
    final double dLon = lon2Rad - lon1Rad;

    // Haversine formula
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c; // Distance in kilometers
  }

  // Calculate bounds to fit all points on map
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
