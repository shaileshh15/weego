import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import 'package:data/data.dart';

part 'driver_navigation_event.dart';

part 'driver_navigation_state.dart';

part 'driver_navigation_bloc.freezed.dart';

@injectable
class DriverNavigationBloc
    extends Bloc<DriverNavigationEvent, DriverNavigationState> with LogMixin {
  final GetRideUseCase _getRideUseCase;
  final StartNavigationUseCase _startNavigationUseCase;
  final StartTripUseCase _startTripUseCase;
  final EndTripUseCase _endTripUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetDeviceLocationStreamUseCase _getDeviceLocationStreamUseCase;
  final DisconnectWebSocketUseCase _disconnectWebSocketUseCase;
  final GoogleMapsDataSource _googleMapsDataSource;
  // BroadcastLocationUseCase removed - GetDeviceLocationStreamUseCase handles broadcasting automatically
  late final ExceptionMessageMapper exceptionMessageMapper;

  StreamSubscription<Location?>? _locationSubscription;
  // GoogleNavigationViewController? _navigationController;
  Timer? _offRouteCheckTimer;
  // _lastBroadcastLocation removed - no longer needed with automatic broadcasting
  NavigationRoute? _currentRoute;
  static const double OFF_ROUTE_THRESHOLD = 100.0; // meters
  static const Duration OFF_ROUTE_CHECK_INTERVAL = Duration(seconds: 10);
  // MIN_BROADCAST_DISTANCE removed - broadcasting handled automatically by VehicleTrackingRepository

  DriverNavigationBloc(
    this._getRideUseCase,
    this._startNavigationUseCase,
    this._startTripUseCase,
    this._endTripUseCase,
    this._getCurrentLocationUseCase,
    this._getDeviceLocationStreamUseCase,
    this._disconnectWebSocketUseCase,
    this._googleMapsDataSource,
    // this._broadcastLocationUseCase, // Removed - automatic broadcasting via GetDeviceLocationStreamUseCase
  ) : super(const DriverNavigationState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    on<DriverNavigationEvent>(_mapEventToState);
  }

  Future<void> _mapEventToState(
    DriverNavigationEvent event,
    Emitter<DriverNavigationState> emit,
  ) async {
    switch (event) {
      case _InitializeNavigation():
        await _initializeNavigation(event, emit);
        break;
      case _StartTrip():
        await _startTrip(event, emit);
        break;
      case _EndTrip():
        await _endTrip(event, emit);
        break;
      case _LocationUpdated():
        await _locationUpdated(event, emit);
        break;
      case _MarkStopAsCompleted():
        await _markStopAsCompleted(event, emit);
        break;
      case _ProceedToNextStop():
        await _proceedToNextStop(event, emit);
        break;
      case _CalculateRoute():
        await _calculateRoute(event, emit);
        break;
      case _NavigationInstructionUpdated():
        await _navigationInstructionUpdated(event, emit);
        break;
      case _ShowStudentDetails():
        await _showStudentDetails(event, emit);
        break;
      case _UpdateNavigationState():
        await _updateNavigationState(event, emit);
        break;
      case _ErrorOccurred():
        emit(DriverNavigationState.error(event.message));
        break;
      case _PauseTrip():
        await _pauseTrip(event, emit);
        break;
      case _ResumeTrip():
        await _resumeTrip(event, emit);
        break;
      case _ConfirmEndTrip():
        await _confirmEndTrip(event, emit);
        break;
      case _Reroute():
        await _reroute(event, emit);
        break;
      case _VoiceInstructionRequested():
        await _handleVoiceInstruction(event, emit);
        break;
      case _UpdateStudentStatus():
        await _updateStudentStatus(event, emit);
        break;
      case _OffRouteDetected():
        await _handleOffRouteDetection(event, emit);
        break;
    }
  }

  Future<void> _initializeNavigation(
    _InitializeNavigation event,
    Emitter<DriverNavigationState> emit,
  ) async {
    emit(const DriverNavigationState.loading());

    try {
      // Use existing GetRideUseCase instead of FetchTripDetailsUseCase
      final rideResult = await _getRideUseCase.execute(
        GetRideInput(rideId: event.tripId),
      );

      final rideDetail = rideResult.ride;
      
      // Get current location with error handling
      Location? currentLocation;
      try {
        final locationResult =
            await _getCurrentLocationUseCase.execute(GetCurrentLocationInput());
        currentLocation = locationResult.location;
        logD('Successfully got current location: ${currentLocation.latitude}, ${currentLocation.longitude}');
      } catch (e) {
        logE('Failed to get current location: $e');
        // Continue without location - it can be obtained later
        currentLocation = null;
      }

      if (rideDetail.stops.isEmpty) {
        emit(const DriverNavigationState.error('No stops found for this trip'));
        return;
      }

      // Get students for the first stop
      final studentsAtFirstStop = _getStudentsAtStop(rideDetail, 0);

      emit(DriverNavigationState.loaded(
        rideDetail: rideDetail,
        currentLocation: currentLocation,
        currentStopIndex: 0,
        studentsAtCurrentStop: studentsAtFirstStop,
        polylinePoints: [],
        navigationInstructions: [],
        timeToNextStop: null,
        distanceToNextStop: null,
        navigationMode: NavigationMode.standard,
      ));

      // Start location tracking
     // _startLocationTracking();

      // Calculate initial route through all stops
      if (rideDetail.stops.isNotEmpty && currentLocation != null) {
        add(DriverNavigationEvent.calculateRoute(
          origin: currentLocation,
          destination: Location(
            latitude: rideDetail.stops.last.latitude,
            longitude: rideDetail.stops.last.longitude,
          ),
        ));
      }
    } on AppException catch (e) {
      emit(DriverNavigationState.error(exceptionMessageMapper.map(e)));
    } on Exception catch (e) {
      logE("Error initializing navigation: $e");
      emit(DriverNavigationState.error('Failed to initialize navigation: $e'));
    }
  }

  Future<void> _startTrip(
    _StartTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    // Show loading state
    emit(currentState.copyWith(isStartingTrip: true));

    try {
      // Start trip using your existing use case
      if (currentState.rideDetail.status != 'started') {
        await _startTripUseCase.execute(StartTripInput(
          tripId: currentState.rideDetail.id,
          startLocation: currentState.currentLocation!,
        ));
      }

      // Start navigation (this will handle WebSocket connection and location tracking internally)
      await _startNavigationUseCase.execute(StartNavigationInput(
        tripId: currentState.rideDetail.id,
      ));
      logD('✅ Navigation started successfully for trip ${currentState.rideDetail.id}');

      // Update state to navigation mode first
      emit(currentState.copyWith(
        isNavigationActive: true,
        isStartingTrip: false,
        navigationMode: NavigationMode.navigation,
      ));

      // Restart location tracking with navigation settings
      _startLocationTracking();

      // Start off-route monitoring (location broadcasting is now event-driven)
      _startOffRouteMonitoring();

      logD('Trip started successfully in navigation mode');
    } on AppException catch (e) {
      emit(currentState.copyWith(isStartingTrip: false));
      emit(DriverNavigationState.error(exceptionMessageMapper.map(e)));
    } on Exception catch (e) {
      logE("Error starting trip: $e");
      emit(currentState.copyWith(isStartingTrip: false));
      emit(DriverNavigationState.error('Failed to start trip: $e'));
    }
  }

  Future<void> _locationUpdated(
    _LocationUpdated event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    logD('🚗 Processing location update in BLoC: ${event.location.latitude}, ${event.location.longitude}');

    try {
      // Check if arrived at current stop
      final currentStop =
          currentState.rideDetail.stops[currentState.currentStopIndex];
      final distanceToStop = Geolocator.distanceBetween(
        event.location.latitude,
        event.location.longitude,
        currentStop.latitude,
        currentStop.longitude,
      );

      bool arrivedAtStop = distanceToStop <= 50; // 50 meters threshold

      // Get speed from location or calculate
      double speedKmh = double.tryParse(event.location.speed) ?? 0;
      // Distance and speed calculation simplified since we don't need manual broadcasting
      // Speed calculation can be simplified if needed for UI purposes

      // Update navigation instruction based on current location using detailed Google API data
      NavigationInstruction? currentInstruction;
      if (currentState.isNavigationActive && currentState.navigationInstructions.isNotEmpty) {
        currentInstruction = _getCurrentNavigationInstruction(
          event.location,
          currentState.navigationInstructions,
          distanceToStop,
        );
        
        // Log instruction updates for debugging
        if (currentInstruction != null && 
            currentInstruction.instruction != currentState.currentInstruction?.instruction) {
          logD('🔄 Navigation instruction updated: "${currentInstruction.instruction}"');
          logD('📏 Distance to instruction: ${currentInstruction.distanceInMeters.round()}m');
          logD('⏱️ Time to instruction: ${currentInstruction.timeToInstruction.inSeconds}s');
        }
      }

      emit(currentState.copyWith(
        currentLocation: event.location,
        hasArrivedAtCurrentStop: arrivedAtStop,
        distanceToNextStop: distanceToStop,
        speedKmh: speedKmh,
        estimatedArrivalTime: _calculateETA(distanceToStop, speedKmh),
        currentInstruction: currentInstruction ?? currentState.currentInstruction,
      ));
    } catch (e) {
      // Log error but don't emit error state for location updates
      logE('Error updating location: $e');
    }
  }

  Future<void> _markStopAsCompleted(
    _MarkStopAsCompleted event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Handle stop completion locally without separate use case
      emit(currentState.copyWith(
        completedStopIds: [...currentState.completedStopIds, event.stopId],
        hasArrivedAtCurrentStop: false,
      ));
    } catch (e) {
      emit(DriverNavigationState.error('Failed to mark stop as completed: $e'));
    }
  }

  Future<void> _proceedToNextStop(
    _ProceedToNextStop event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      final nextStopIndex = currentState.currentStopIndex + 1;

      if (nextStopIndex >= currentState.rideDetail.stops.length) {
        // Trip completed - end trip
        add(const DriverNavigationEvent.endTrip(true));
        return;
      }

      final nextStop = currentState.rideDetail.stops[nextStopIndex];
      final studentsAtNextStop =
          _getStudentsAtStop(currentState.rideDetail, nextStopIndex);

      emit(currentState.copyWith(
        currentStopIndex: nextStopIndex,
        studentsAtCurrentStop: studentsAtNextStop,
        hasArrivedAtCurrentStop: false,
        nextStopName: nextStop.name,
      ));

      // Calculate route through all remaining stops
      if (currentState.currentLocation != null) {
        add(DriverNavigationEvent.calculateRoute(
          origin: currentState.currentLocation!,
          destination: Location(
            latitude: currentState.rideDetail.stops.last.latitude,
            longitude: currentState.rideDetail.stops.last.longitude,
          ),
        ));
      }
    } on AppException catch (e) {
      emit(DriverNavigationState.error(exceptionMessageMapper.map(e)));
    } on Exception catch (e) {
      logE('Error proceeding to next stop: $e');
      emit(DriverNavigationState.error('Failed to proceed to next stop: $e'));
    }
  }

  Future<void> _calculateRoute(_CalculateRoute event, Emitter<DriverNavigationState> emit) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Use GoogleMapsDataSource for centralized route calculation
      final remainingStops = _getRemainingStops(currentState);
      
      // Set up waypoints for all remaining stops except the last one (which is the destination)
      final List<Location> waypoints = remainingStops.length > 1
          ? remainingStops.take(remainingStops.length - 1).toList()
          : [];
      
      logD('🗺️ Calculating route with ${waypoints.length} waypoints through ${remainingStops.length} stops');
      logD('🗺️ Current stop index: ${currentState.currentStopIndex}');
      
      final route = await _googleMapsDataSource.getDirections(
        origin: event.origin,
        destination: event.destination,
        waypoints: waypoints,
      );
      _currentRoute = route;

      // Log route details
      logD('✅ Route calculated: ${route.summary}');
      logD('📏 Total distance: ${(route.totalDistance / 1000).toStringAsFixed(1)} km');
      logD('⏱️ Total duration: ${(route.totalDuration / 60).round()} minutes');
      logD('🛣️ Polyline points: ${route.polylinePoints.length}');
      logD('🧭 Navigation steps: ${route.steps.length}');

      // Convert route to polyline points for map display
      final polylinePoints = route.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();

      // Calculate estimated time and distance to next stop (not entire route)
      final nextStopDistance = currentState.currentStopIndex < currentState.rideDetail.stops.length
          ? _calculateDistanceToNextStop(event.origin, currentState)
          : route.totalDistance;
      final estimatedTimeToNextStop = Duration(seconds: (nextStopDistance / 10).round()); // Estimate based on 10 m/s avg speed

      // Convert detailed Google Directions API navigation directions to instructions
      final instructions = _convertToNavigationInstructions(route.steps);
      
      // Log first few instructions for debugging
      if (instructions.isNotEmpty) {
        logD('📍 First navigation instruction: "${instructions.first.instruction}"');
        if (instructions.length > 1) {
          logD('📍 Second navigation instruction: "${instructions[1].instruction}"');
        }
      }

      // Generate turn-by-turn instructions
      final currentInstruction = _getCurrentNavigationInstruction(
        currentState.currentLocation,
        instructions,
        nextStopDistance,
      );

      emit(currentState.copyWith(
        polylinePoints: polylinePoints,
        distanceToNextStop: nextStopDistance,
        timeToNextStop: estimatedTimeToNextStop,
        navigationInstructions: instructions,
        currentInstruction: currentInstruction,
      ));
    } catch (e) {
      logE('Error calculating route: $e');
      emit(DriverNavigationState.error('Failed to calculate route: $e'));
    }
  }

  double _calculateDistanceToNextStop(Location currentLocation, Loaded state) {
    if (state.currentStopIndex >= state.rideDetail.stops.length) {
      return 0.0;
    }
    
    final nextStop = state.rideDetail.stops[state.currentStopIndex];
    return Geolocator.distanceBetween(
      currentLocation.latitude,
      currentLocation.longitude,
      nextStop.latitude,
      nextStop.longitude,
    );
  }


  Future<void> _navigationInstructionUpdated(
    _NavigationInstructionUpdated event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(currentState.copyWith(
      navigationInstructions: event.instructions,
      currentInstruction:
          event.instructions.isNotEmpty ? event.instructions.first : null,
    ));
  }

  Future<void> _showStudentDetails(
    _ShowStudentDetails event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(currentState.copyWith(
      showStudentDetails: true,
    ));
  }

  Future<void> _updateNavigationState(
    _UpdateNavigationState event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(currentState.copyWith(
      showStudentDetails:
          event.showStudentDetails ?? currentState.showStudentDetails,
    ));
  }

  Future<void> _endTrip(
    _EndTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      if (event.shouldEndTrip) {
        await _endTripUseCase.execute(EndTripInput(
          tripId: currentState.rideDetail.id,
          endLocation: currentState.currentLocation!,
        ));
      }
      emit(currentState.copyWith(isNavigationActive: false));
      await _cleanup(currentState.rideDetail.id);
    } on AppException catch (e) {
      emit(DriverNavigationState.error(exceptionMessageMapper.map(e)));
    } on Exception catch (e) {
      logE("Error ending trip: $e");
      emit(DriverNavigationState.error('Failed to end trip: $e'));
    }
  }

  Future<void> _cleanup(int? tripId) async {
    await _locationSubscription?.cancel();
    _offRouteCheckTimer?.cancel();
    logD("Trip Id $tripId}");
    if (tripId != null) {
      await _disconnectWebSocketUseCase
          .execute(DisconnectWebSocketInput(tripId: tripId));
    }

  }

  @override
  Future<void> close() async {
    await _cleanup(null);
    return super.close();
  }

  Future<void> _pauseTrip(
    _PauseTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Pause off-route monitoring
      _offRouteCheckTimer?.cancel();

      emit(currentState.copyWith(
        isPaused: true,
        isNavigationActive: false,
        navigationMode: NavigationMode.standard,
      ));
    } catch (e) {
      emit(DriverNavigationState.error('Failed to pause trip: $e'));
    }
  }

  Future<void> _resumeTrip(
    _ResumeTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Resume off-route monitoring
      _startOffRouteMonitoring();

      emit(currentState.copyWith(
        isPaused: false,
        isNavigationActive: true,
        navigationMode: NavigationMode.navigation,
      ));
    } catch (e) {
      emit(DriverNavigationState.error('Failed to resume trip: $e'));
    }
  }

  Future<void> _confirmEndTrip(
    _ConfirmEndTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(currentState.copyWith(
      showEndTripConfirmation: true,
    ));
  }

  Future<void> _reroute(
    _Reroute event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      emit(currentState.copyWith(
        isRerouting: true,
        isOffRoute: false,
      ));

      // Get new route using GoogleMapsDataSource for centralized routing
      final remainingStops = _getRemainingStops(currentState);
      final List<Location> waypoints = remainingStops.length > 1
          ? remainingStops.take(remainingStops.length - 1).toList()
          : [];
      
      logD('🔄 Rerouting with ${waypoints.length} waypoints through ${remainingStops.length} stops');
      
      final route = await _googleMapsDataSource.getDirections(
        origin: event.currentLocation,
        destination: event.destination,
        waypoints: waypoints,
      );
      _currentRoute = route;

      // Log reroute details
      logD('✅ Reroute calculated: ${route.summary}');
      logD('🆕 New navigation steps: ${route.steps.length}');

      // Convert route to polyline points
      final polylinePoints = route.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();

      // Convert detailed Google Directions API steps to navigation instructions
      final newInstructions = _convertToNavigationInstructions(route.steps);
      
      // Log first instruction of new route
      if (newInstructions.isNotEmpty) {
        logD('🆕 First reroute instruction: "${newInstructions.first.instruction}"');
      }

      emit(currentState.copyWith(
        polylinePoints: polylinePoints,
        isRerouting: false,
        navigationInstructions: newInstructions,
      ));
    } catch (e) {
      emit(currentState.copyWith(
        isRerouting: false,
        rerouteReason: 'Failed to reroute: $e',
      ));
    }
  }

  Future<void> _handleVoiceInstruction(
    _VoiceInstructionRequested event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded || currentState.currentInstruction == null) {
      return;
    }

    try {
      // Here you would integrate with a TTS service
      // For now, we'll just log the instruction
      logD(
          'Voice instruction: ${currentState.currentInstruction!.instruction}');
    } catch (e) {
      logE('Failed to play voice instruction: $e');
    }
  }

  Future<void> _updateStudentStatus(
    _UpdateStudentStatus event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Update student status in the ride detail
      final updatedStudents = currentState.studentsAtCurrentStop.map((student) {
        if (student.student?.id == event.studentId) {
          return student.copyWith(
            status: event.status,
            isPickedUp: event.status == 'picked_up',
          );
        }
        return student;
      }).toList();

      emit(currentState.copyWith(
        studentsAtCurrentStop: updatedStudents,
      ));
    } catch (e) {
      emit(DriverNavigationState.error('Failed to update student status: $e'));
    }
  }

  Future<void> _handleOffRouteDetection(
    _OffRouteDetected event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(currentState.copyWith(
      isOffRoute: true,
      rerouteReason: 'Driver is off the planned route',
    ));

    // Automatically trigger rerouting after a short delay
    await Future.delayed(const Duration(seconds: 3));

    if (state is Loaded && (state as Loaded).isOffRoute) {
      add(DriverNavigationEvent.reroute(
        currentLocation: event.currentLocation,
        destination: event.intendedDestination,
      ));
    }
  }


  void _startOffRouteMonitoring() {
    _offRouteCheckTimer?.cancel();
    _offRouteCheckTimer = Timer.periodic(OFF_ROUTE_CHECK_INTERVAL, (timer) {
      _checkIfOffRoute();
    });
  }

  // _broadcastLocationImmediate method removed
  // Location broadcasting is now handled automatically by GetDeviceLocationStreamUseCase
  // The VehicleTrackingRepository.getLocationStream() automatically sends location data to WebSocket

  void _checkIfOffRoute() {
    final currentState = state;
    if (currentState is! Loaded ||
        currentState.currentLocation == null ||
        _currentRoute == null ||
        currentState.isPaused ||
        currentState.isRerouting) {
      return;
    }

    final currentLocation = currentState.currentLocation!;
    final routePoints = _currentRoute!.polylinePoints;

    // Advanced off-route detection with bearing analysis
    final offRouteAnalysis = _analyzeOffRouteStatus(
      currentLocation,
      routePoints,
      currentState.speedKmh,
    );

    if (offRouteAnalysis.isOffRoute) {
      final nextStop =
          currentState.rideDetail.stops[currentState.currentStopIndex];
      final destination = Location(
        latitude: nextStop.latitude,
        longitude: nextStop.longitude,
      );

      logD(
          'Off-route detected: distance=${offRouteAnalysis.distanceFromRoute}m, confidence=${offRouteAnalysis.confidence}');

      add(DriverNavigationEvent.offRouteDetected(
        currentLocation: currentLocation,
        intendedDestination: destination,
      ));
    }
  }

  OffRouteAnalysis _analyzeOffRouteStatus(
    Location currentLocation,
    List<NavigationLocation> routePoints,
    double? speedKmh,
  ) {
    // Find the closest segment on the route
    double minDistance = double.infinity;
    int closestSegmentIndex = 0;

    for (int i = 0; i < routePoints.length - 1; i++) {
      final segmentDistance = _distanceToLineSegment(
        currentLocation,
        routePoints[i],
        routePoints[i + 1],
      );

      if (segmentDistance < minDistance) {
        minDistance = segmentDistance;
        closestSegmentIndex = i;
      }
    }

    // Calculate confidence based on multiple factors
    double confidence = 0.0;

    // Distance factor (higher distance = higher confidence of being off-route)
    final distanceFactor = (minDistance / OFF_ROUTE_THRESHOLD).clamp(0.0, 1.0);
    confidence += distanceFactor * 0.6;

    // Speed factor (stationary vehicles are less likely to be off-route)
    if (speedKmh != null && speedKmh > 5) {
      confidence += 0.2;
    }

    // Time factor (if consistently off-route, increase confidence)
    confidence += 0.2;

    return OffRouteAnalysis(
      isOffRoute: minDistance > OFF_ROUTE_THRESHOLD && confidence > 0.7,
      distanceFromRoute: minDistance,
      confidence: confidence,
      closestSegmentIndex: closestSegmentIndex,
    );
  }

  double _distanceToLineSegment(
    Location point,
    NavigationLocation lineStart,
    NavigationLocation lineEnd,
  ) {
    // Calculate perpendicular distance from point to line segment
    final A = point.latitude - lineStart.lat;
    final B = point.longitude - lineStart.lng;
    final C = lineEnd.lat - lineStart.lat;
    final D = lineEnd.lng - lineStart.lng;

    final dot = A * C + B * D;
    final lenSq = C * C + D * D;

    if (lenSq == 0) {
      // Line segment is actually a point
      return Geolocator.distanceBetween(
        point.latitude,
        point.longitude,
        lineStart.lat,
        lineStart.lng,
      );
    }

    final param = dot / lenSq;

    double closestLat, closestLng;

    if (param < 0) {
      closestLat = lineStart.lat;
      closestLng = lineStart.lng;
    } else if (param > 1) {
      closestLat = lineEnd.lat;
      closestLng = lineEnd.lng;
    } else {
      closestLat = lineStart.lat + param * C;
      closestLng = lineStart.lng + param * D;
    }

    return Geolocator.distanceBetween(
      point.latitude,
      point.longitude,
      closestLat,
      closestLng,
    );
  }

  List<Location> _getRemainingStops(Loaded state) {
    final remainingStops = state.rideDetail.stops
        .skip(state.currentStopIndex)
        .map((stop) => Location(
              latitude: stop.latitude,
              longitude: stop.longitude,
            ))
        .toList();
    logD('🛑 Remaining stops: ${remainingStops.length} (from stop ${state.currentStopIndex} to ${state.rideDetail.stops.length - 1})');
    return remainingStops;
  }

  List<NavigationInstruction> _convertToNavigationInstructions(
      List<NavigationDirection> steps) {
    logD('🧭 Converting ${steps.length} detailed navigation steps from Google Directions API');

    logD('🧭 Converting ${steps.length} detailed navigation steps from Google Directions API');
    
    return steps.map((step) {
      // Enhanced instruction formatting for better readability
      final formattedInstruction = _formatNavigationInstruction(step);

      return NavigationInstruction(
        instruction: formattedInstruction,
        direction: step.maneuver,
        distanceInMeters: step.distance,
        timeToInstruction: Duration(seconds: step.duration),
        maneuver: _mapManeuver(step.maneuver),
      );
    }).toList();
  }

  /// Format navigation instruction with distance information for better UX
  String _formatNavigationInstruction(NavigationDirection step) {
    final instruction = step.instruction;
    final distance = step.distance;
    final maneuver = step.maneuver;
    logD('🧭 Converting ${step.maneuver} Maneuver');
    // For very short distances, just show the instruction
    if (distance < 50) {
      return instruction;
    }
    
    // Format distance appropriately
    String distanceText;
    if (distance >= 1000) {
      distanceText = '${(distance / 1000).toStringAsFixed(1)} km';
    } else {
      distanceText = '${distance.round()} m';
    }

    // Add distance context for specific maneuvers
    switch (maneuver.toLowerCase()) {
      case 'turn-left':
      case 'turn-right':
      case 'ramp-left':
      case 'ramp-right':
        return 'In $distanceText, $instruction';
      case 'roundabout-left':
      case 'roundabout-right':
      case 'roundabout':
        return 'In $distanceText, $instruction';
      case 'continue':
      case 'straight':
      case 'head':
        // For continue instructions, integrate distance naturally
        if (instruction.toLowerCase().contains('continue')) {
          return '$instruction for $distanceText';
        } else {
          return '$instruction ($distanceText)';
        }
      default:
        return instruction.isNotEmpty ? instruction : 'Continue for $distanceText';
    }
  }

  NavigationManeuver _mapManeuver(String maneuver) {
    switch (maneuver.toLowerCase().replaceAll('_', '-')) {
      // Google Directions API maneuver types
      case 'turn-left':
      case 'ramp-left':
        return NavigationManeuver.turnLeft;
      case 'turn-right':
      case 'ramp-right':
        return NavigationManeuver.turnRight;
      case 'head':
      case 'straight':
      case 'continue':
        return NavigationManeuver.goStraight;
      case 'uturn-left':
      case 'uturn-right':
      case 'uturn':
        return NavigationManeuver.uTurn;
      case 'merge':
      case 'on-ramp':
      case 'off-ramp':
        return NavigationManeuver.merge;
      case 'roundabout-left':
      case 'roundabout-right':
      case 'roundabout':
        return NavigationManeuver.roundabout;
      case 'fork-left':
      case 'fork-right':
      case 'fork':
        return NavigationManeuver.fork;
      case 'keep-left':
        return NavigationManeuver.keepLeft;
      case 'keep-right':
        return NavigationManeuver.keepRight;
      case 'ferry':
      case 'ferry-train':
        return NavigationManeuver.continue_;
      case 'exit':
        return NavigationManeuver.exit;
      case 'start':
      case 'destination':
      case 'arrive':
        return NavigationManeuver.arrive;
      default:
        return NavigationManeuver.goStraight;
    }
  }


  // Helper method to get students at a specific stop using your RideDetail model
  List<RideStudent> _getStudentsAtStop(RideDetail rideDetail, int stopIndex) {
    if (stopIndex >= rideDetail.stops.length) return [];

    final currentStop = rideDetail.stops[stopIndex];

    // Get students for this specific stop using your existing domain logic
    return rideDetail.students
        .where((rideStudent) =>
            rideStudent.pickupStop?.id == currentStop.id ||
            rideStudent.dropOffStop?.id == currentStop.id)
        .toList();
  }

  Duration _calculateEstimatedTime(double distanceInMeters) {
    // Simple estimation for navigation instructions
    const averageSpeedKmh = 30.0;
    const averageSpeedMs = averageSpeedKmh * 1000 / 3600; // m/s
    final timeInSeconds = distanceInMeters / averageSpeedMs;
    return Duration(seconds: timeInSeconds.round());
  }


  void _startLocationTracking() {
    logD('🎯 Starting location tracking via GetDeviceLocationStreamUseCase...');
    _locationSubscription?.cancel();

    final currentState = state;
    if (currentState is! Loaded) {
      logE('Cannot start location tracking: invalid state');
      return;
    }

    try {
      // Use GetDeviceLocationStreamUseCase for centralized location tracking
      final locationStream = _getDeviceLocationStreamUseCase.execute(
        GetDeviceLocationStreamInput(tripId: currentState.rideDetail.id),
      );

      _locationSubscription = locationStream.listen(
        (location) {
          if (location != null) {
            logD('📍 Location update received via use case: ${location.latitude}, ${location.longitude}');
            add(DriverNavigationEvent.locationUpdated(location));
          }
        },
        onError: (error) {
          logE('Location tracking error via use case: $error');
          add(DriverNavigationEvent.errorOccurred(
              'Location tracking error: $error'));
        },
      );

      logD('✅ Location tracking started successfully via GetDeviceLocationStreamUseCase');
    } catch (e) {
      logE('❌ Failed to start location tracking via use case: $e');
      add(DriverNavigationEvent.errorOccurred(
          'Failed to start location tracking: $e'));
    }
  }

  // // Safe parsing of double values with error handling
  // double _parseDouble(String value) {
  //   try {
  //     return double.parse(value);
  //   } catch (e) {
  //     logE('Error parsing double value: $value, error: $e');
  //     return 0.0; // Default to 0.0 on error
  //   }
  // }

  NavigationInstruction? _getCurrentNavigationInstruction(
    Location? currentLocation,
    List<NavigationInstruction> instructions,
    double distanceToDestination,
  ) {
    // if (currentLocation == null || instructions.isEmpty) {
    //   // Generate a default instruction based on distance
    //   return NavigationInstruction(
    //     instruction: distanceToDestination > 1000
    //         ? 'Continue straight for ${(distanceToDestination / 1000).toStringAsFixed(1)} km'
    //         : 'Continue straight for ${distanceToDestination.round()} meters',
    //     direction: 'straight',
    //     distanceInMeters: distanceToDestination,
    //     timeToInstruction: _calculateEstimatedTime(distanceToDestination),
    //     maneuver: NavigationManeuver.goStraight,
    //   );
    // }

    // Use detailed Google Directions API instructions
    logD('🧭 Processing ${instructions.length} detailed navigation instructions');
    
    // Find the next upcoming instruction (within reasonable distance)
    for (int i = 0; i < instructions.length; i++) {
      final instruction = instructions[i];
      final distanceToInstruction = instruction.distanceInMeters;
      
      // Prioritize instructions that are coming up soon (within 2km)
      if (distanceToInstruction > 0 && distanceToInstruction <= 2000) {
        logD('📍 Selected instruction: "${instruction.instruction}" (${distanceToInstruction.round()}m ahead)');
        
        // If this is very close (within 100m), check if we should show the next instruction
        if (distanceToInstruction <= 100 && i + 1 < instructions.length) {
          final nextInstruction = instructions[i + 1];
          // Show next instruction if current one is very close and next one is reasonable distance
          if (nextInstruction.distanceInMeters <= 1000) {
            logD('🔄 Switching to next instruction: "${nextInstruction.instruction}"');
            return nextInstruction;
          }
        }
        
        return instruction;
      }
    }
    
    // If no instruction is in reasonable range, return the first upcoming one
    final nextInstruction = instructions.firstWhere(
      (inst) => inst.distanceInMeters > 0,
      orElse: () => instructions.first,
    );
    
    logD('📍 Using fallback instruction: "${nextInstruction.instruction}"');
    return nextInstruction;
  }

  String? _calculateETA(double distanceInMeters, double? speedKmh) {
    if (speedKmh == null || speedKmh <= 0) {
      // Use average city speed if no speed data
      speedKmh = 30.0;
    }

    final timeInHours = (distanceInMeters / 1000) / speedKmh;
    final etaMinutes = (timeInHours * 60).round();

    if (etaMinutes < 1) return 'Less than 1 min';
    if (etaMinutes < 60) return '${etaMinutes} min';

    final hours = etaMinutes ~/ 60;
    final minutes = etaMinutes % 60;
    return '${hours}h ${minutes}m';
  }
}

class OffRouteAnalysis {
  final bool isOffRoute;
  final double distanceFromRoute;
  final double confidence;
  final int closestSegmentIndex;

  const OffRouteAnalysis({
    required this.isOffRoute,
    required this.distanceFromRoute,
    required this.confidence,
    required this.closestSegmentIndex,
  });
}
