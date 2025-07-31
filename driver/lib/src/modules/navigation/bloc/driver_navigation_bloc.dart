import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import 'package:data/data.dart';
import '../model/navigation_instruction.dart';
import '../services/route_based_instruction_manager.dart';
import '../services/route_progress_tracker.dart';

part 'driver_navigation_event.dart';

part 'driver_navigation_state.dart';

part 'driver_navigation_bloc.freezed.dart';

/// Route segment cache for stop completion optimization
class RouteSegmentCache {
  final Map<String, NavigationRoute> _segmentCache = {};
  
  /// Generate cache key for route segment
  String _createCacheKey(Location from, Location to, int stopIndex) {
    return '${from.latitude.toStringAsFixed(6)}_${from.longitude.toStringAsFixed(6)}'
           '_${to.latitude.toStringAsFixed(6)}_${to.longitude.toStringAsFixed(6)}'
           '_stop_$stopIndex';
  }
  
  /// Cache a route segment for future use
  void cacheSegment(Location from, Location to, int stopIndex, NavigationRoute route) {
    final key = _createCacheKey(from, to, stopIndex);
    _segmentCache[key] = route;
  }
  
  /// Get cached route segment if available
  NavigationRoute? getCachedSegment(Location from, Location to, int stopIndex) {
    final key = _createCacheKey(from, to, stopIndex);
    return _segmentCache[key];
  }
  
  /// Clear cache for new trip
  void clearCache() {
    _segmentCache.clear();
  }
  
  /// Get cache statistics
  int get cacheSize => _segmentCache.length;
}

@Injectable()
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
  late final ExceptionMessageMapper exceptionMessageMapper;

  StreamSubscription<Location?>? _locationSubscription;
  Timer? _offRouteCheckTimer;
  NavigationRoute? _currentRoute;
  static const double OFF_ROUTE_THRESHOLD = 100.0;
  static const Duration OFF_ROUTE_CHECK_INTERVAL = Duration(seconds: 10);
  
  // Route segment cache for stop completion optimization
  final RouteSegmentCache _routeCache = RouteSegmentCache();
  
  // New route-based navigation services
  late final RouteBasedInstructionManager _instructionManager;
  late final RouteProgressTracker _progressTracker;

  DriverNavigationBloc(
    this._getRideUseCase,
    this._startNavigationUseCase,
    this._startTripUseCase,
    this._endTripUseCase,
    this._getCurrentLocationUseCase,
    this._getDeviceLocationStreamUseCase,
    this._disconnectWebSocketUseCase,
    this._googleMapsDataSource,
  ) : super(const DriverNavigationState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    
    // Initialize route-based navigation services
    _instructionManager = RouteBasedInstructionManager();
    _progressTracker = RouteProgressTracker(_instructionManager);
    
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

    // Clear route cache for new trip
    _routeCache.clearCache();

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


      // Calculate initial route through all stops and pre-cache segments
      if (rideDetail.stops.isNotEmpty && currentLocation != null) {
        // Pre-cache all route segments for future use
        _preCacheRouteSegments(currentLocation, rideDetail.stops);
        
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

      // Update navigation instruction using route-based system
      NavigationInstruction? currentInstruction;
      if (currentState.isNavigationActive && _instructionManager.isInitialized) {
        final progressUpdate = _progressTracker.updatePosition(event.location);
        currentInstruction = progressUpdate.state.currentInstruction;
        
        // Log instruction updates with route progress for debugging
        if (currentInstruction != null && 
            currentInstruction.instruction != currentState.currentInstruction?.instruction) {
          logD('🧭 Route-based instruction updated: "${currentInstruction.instruction}"');
          logD('📊 Route progress: ${progressUpdate.state.routeCompletionPercentage.toStringAsFixed(1)}%');
          logD('📏 Distance to instruction: ${progressUpdate.state.routeProgress?.distanceToNextInstruction.round() ?? 0}m');
          logD('🎯 Vehicle snapped to route: ${!progressUpdate.state.isOffRoute}');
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
      ));

      // No route recalculation - just change colors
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
      final remainingStops = _getRemainingStops(currentState);
      
      if (remainingStops.isEmpty) {
        return;
      }
      
      // Calculate route segments individually
      final combinedRoute = await _calculateSegmentedRoute(
        event.origin,
        remainingStops,
        currentState.currentStopIndex,
      );
      
      _currentRoute = combinedRoute;

      // Enhanced route logging
      logD('✅ Segmented route calculated successfully: ${combinedRoute.summary}');
      logD('📏 Total distance: ${(combinedRoute.totalDistance / 1000).toStringAsFixed(1)} km');
      logD('⏱️ Total duration: ${(combinedRoute.totalDuration / 60).round()} minutes');
      logD('🛣️ Combined polyline points: ${combinedRoute.polylinePoints.length}');
      logD('🧭 Combined navigation steps: ${combinedRoute.steps.length}');
      
      // Validate polyline points
      final routeValidation = _validateRoute(combinedRoute, remainingStops);
      if (!routeValidation.isValid) {
        logD('⚠️ Route validation failed: ${routeValidation.issues.join(", ")}');
        logD('🔄 Falling back to simple route due to validation issues');
        await _calculateSimpleRoute(event, emit, currentState);
        return;
      } else {
        logD('✅ Route validation passed: ${routeValidation.summary}');
      }

      // Convert route to polyline points for map display
      final polylinePoints = combinedRoute.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();

      // Calculate estimated time and distance to next stop
      final nextStopDistance = currentState.currentStopIndex < currentState.rideDetail.stops.length
          ? _calculateDistanceToNextStop(event.origin, currentState)
          : combinedRoute.totalDistance;
      final estimatedTimeToNextStop = Duration(seconds: (nextStopDistance / 10).round());

      // Convert detailed navigation directions to instructions
      final instructions = _convertToNavigationInstructions(combinedRoute.steps);
      
      // Enhanced instruction logging
      if (instructions.isNotEmpty) {
        logD('📍 Navigation instructions generated: ${instructions.length} total');
        for (int i = 0; i < math.min(3, instructions.length); i++) {
          logD('📍 Instruction ${i + 1}: "${instructions[i].instruction}"');
        }
      } else {
        logD('⚠️ Warning: No navigation instructions generated');
      }

      // Initialize route-based instruction manager with new route data
      _instructionManager.initializeRoute(
        routePolyline: polylinePoints,
        instructions: instructions,
      );
      
      // Start route progress tracking
      _progressTracker.startTracking();
      
      // Generate turn-by-turn instructions using route-based system
      NavigationInstruction? currentInstruction;
      if (currentState.currentLocation != null && _instructionManager.isInitialized) {
        final progressUpdate = _progressTracker.updatePosition(currentState.currentLocation!);
        currentInstruction = progressUpdate.state.currentInstruction;
        
        if (currentInstruction != null) {
          logD('🧭 Route-based instruction initialized: "${currentInstruction.instruction}"');
          logD('📊 Route progress: ${progressUpdate.state.routeCompletionPercentage.toStringAsFixed(1)}%');
        } else {
          logD('⚠️ No route-based instruction available');
        }
      }

      emit(currentState.copyWith(
        polylinePoints: polylinePoints,
        distanceToNextStop: nextStopDistance,
        timeToNextStop: estimatedTimeToNextStop,
        navigationInstructions: instructions,
        currentInstruction: currentInstruction ?? (instructions.isNotEmpty ? instructions.first : null),
      ));
      
      logD('✅ Segmented route calculation completed and state updated');
    } catch (e) {
      logE('❌ Error calculating segmented route: $e');
      logD('🔄 Falling back to simple route calculation');
      await _calculateSimpleRoute(event, emit, currentState);
    }
  }

  /// Calculate route by combining individual segments between consecutive stops
  Future<NavigationRoute> _calculateSegmentedRoute(
    Location origin,
    List<Location> remainingStops,
    int currentStopIndex,
  ) async {
    logD('🔗 Calculating ${remainingStops.length} individual route segments');
    
    final allPoints = [origin, ...remainingStops];
    final combinedPolylinePoints = <NavigationLocation>[];
    final combinedSteps = <NavigationDirection>[];
    double totalDistance = 0.0;
    int totalDuration = 0;
    
    // Calculate route for each consecutive pair of points
    for (int i = 0; i < allPoints.length - 1; i++) {
      final segmentOrigin = allPoints[i];
      final segmentDestination = allPoints[i + 1];
      
      logD('🛣️ Segment ${i + 1}: ${segmentOrigin.latitude.toStringAsFixed(4)},${segmentOrigin.longitude.toStringAsFixed(4)} to ${segmentDestination.latitude.toStringAsFixed(4)},${segmentDestination.longitude.toStringAsFixed(4)}');
      
      try {
        // Check cache first for stop completion scenario
        final segmentStopIndex = currentStopIndex + i;
        NavigationRoute? segmentRoute = _routeCache.getCachedSegment(
          segmentOrigin, 
          segmentDestination, 
          segmentStopIndex,
        );
        
        if (segmentRoute == null) {
          // Cache miss - calculate individual segment route
          segmentRoute = await _googleMapsDataSource.getDirections(
            origin: segmentOrigin,
            destination: segmentDestination,
            waypoints: [], // No waypoints for individual segments
          );
          
          // Cache the result for future use
          _routeCache.cacheSegment(
            segmentOrigin, 
            segmentDestination, 
            segmentStopIndex, 
            segmentRoute,
          );
        }
        
        logD('✅ Segment ${i + 1} calculated: ${segmentRoute.polylinePoints.length} points, ${(segmentRoute.totalDistance / 1000).toStringAsFixed(1)}km');
        
        // Combine polyline points (avoid duplicating connection points)
        if (i == 0) {
          // First segment: add all points
          combinedPolylinePoints.addAll(segmentRoute.polylinePoints);
        } else {
          // Subsequent segments: skip first point to avoid duplication
          if (segmentRoute.polylinePoints.isNotEmpty) {
            combinedPolylinePoints.addAll(segmentRoute.polylinePoints.skip(1));
          }
        }
        
        // Combine navigation steps
        combinedSteps.addAll(segmentRoute.steps);
        
        // Accumulate totals
        totalDistance += segmentRoute.totalDistance;
        totalDuration += segmentRoute.totalDuration;
        
      } catch (e) {
        logE('❌ Failed to calculate segment ${i + 1}: $e');
        
        // Fallback: create straight line segment with intermediate points
        logD('🔄 Creating fallback segment ${i + 1}');
        final fallbackPoints = _createFallbackSegment(segmentOrigin, segmentDestination);
        
        if (i == 0) {
          combinedPolylinePoints.addAll(fallbackPoints);
        } else {
          if (fallbackPoints.isNotEmpty) {
            combinedPolylinePoints.addAll(fallbackPoints.skip(1));
          }
        }
        
        // Add simple step for fallback
        final segmentDistance = Geolocator.distanceBetween(
          segmentOrigin.latitude, segmentOrigin.longitude,
          segmentDestination.latitude, segmentDestination.longitude,
        );
        
        combinedSteps.add(NavigationDirection(
          instruction: 'Continue towards stop ${currentStopIndex + i + 1}',
          distance: segmentDistance,
          duration: (segmentDistance / 10).round(), // 10 m/s average
          maneuver: 'straight',
          startLocation: NavigationLocation(lat: segmentOrigin.latitude, lng: segmentOrigin.longitude),
          endLocation: NavigationLocation(lat: segmentDestination.latitude, lng: segmentDestination.longitude),
        ));
        
        totalDistance += segmentDistance;
        totalDuration += (segmentDistance / 10).round();
      }
    }
    
    logD('✅ Combined route: ${combinedPolylinePoints.length} total points, ${combinedSteps.length} total steps');
    
    return NavigationRoute(
      steps: combinedSteps,
      polylinePoints: combinedPolylinePoints,
      totalDistance: totalDistance,
      totalDuration: totalDuration,
      summary: 'Segmented route through ${remainingStops.length} stops',
    );
  }
  
  /// Create fallback segment with intermediate points
  List<NavigationLocation> _createFallbackSegment(Location start, Location end) {
    final points = <NavigationLocation>[];
    
    // Add start point
    points.add(NavigationLocation(lat: start.latitude, lng: start.longitude));
    
    // Calculate distance and add appropriate number of intermediate points
    final distance = Geolocator.distanceBetween(
      start.latitude, start.longitude,
      end.latitude, end.longitude,
    );
    
    // Add intermediate points based on distance
    final intermediateCount = (distance / 200).round().clamp(2, 10); // Every ~200m, max 10 points
    
    for (int i = 1; i <= intermediateCount; i++) {
      final fraction = i / (intermediateCount + 1);
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;
      
      // Add slight curve to avoid perfect straight line
      final curveOffset = math.sin(fraction * math.pi) * 0.001;
      
      points.add(NavigationLocation(
        lat: lat + curveOffset,
        lng: lng + curveOffset,
      ));
    }
    
    // Add end point
    points.add(NavigationLocation(lat: end.latitude, lng: end.longitude));
    
    return points;
  }
  
  /// Fallback to simple route calculation (original approach)
  Future<void> _calculateSimpleRoute(
    _CalculateRoute event,
    Emitter<DriverNavigationState> emit,
    Loaded currentState,
  ) async {
    try {
      logD('🔄 Using simple route calculation as fallback');
      
      final route = await _googleMapsDataSource.getDirections(
        origin: event.origin,
        destination: event.destination,
        waypoints: [],
      );
      
      _currentRoute = route;
      
      final polylinePoints = route.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();
      
      final instructions = _convertToNavigationInstructions(route.steps);
      final nextStopDistance = _calculateDistanceToNextStop(event.origin, currentState);
      final estimatedTimeToNextStop = Duration(seconds: (nextStopDistance / 10).round());
      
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
      
      logD('✅ Simple route calculation completed');
    } catch (e) {
      logE('❌ Simple route calculation also failed: $e');
      emit(DriverNavigationState.error('Failed to calculate route: $e'));
    }
  }

  /// Validate route quality before using it
  RouteValidationResult _validateRoute(NavigationRoute route, List<Location> stops) {
    final issues = <String>[];
    
    // Check basic route data
    if (route.polylinePoints.isEmpty) {
      issues.add('No polyline points');
    }
    
    if (route.steps.isEmpty) {
      issues.add('No navigation steps');
    }
    
    if (route.totalDistance <= 0) {
      issues.add('Invalid total distance');
    }
    
    // Check polyline density
    if (route.polylinePoints.isNotEmpty) {
      final averageSpacing = route.totalDistance / route.polylinePoints.length;
      if (averageSpacing > 500) { // More than 500m between points on average
        issues.add('Polyline too sparse (${averageSpacing.toStringAsFixed(0)}m avg spacing)');
      }
      
      // Check for large gaps in polyline
      var largeGaps = 0;
      for (int i = 0; i < route.polylinePoints.length - 1; i++) {
        final p1 = route.polylinePoints[i];
        final p2 = route.polylinePoints[i + 1];
        final distance = Geolocator.distanceBetween(p1.lat, p1.lng, p2.lat, p2.lng);
        if (distance > 1000) { // 1km gap
          largeGaps++;
        }
      }
      
      if (largeGaps > 0) {
        issues.add('$largeGaps large gaps (>1km) in polyline');
      }
    }
    
    final isValid = issues.isEmpty;
    final summary = isValid 
        ? '${route.polylinePoints.length} points, ${route.steps.length} steps, ${(route.totalDistance / 1000).toStringAsFixed(1)}km'
        : 'Failed validation';
    
    return RouteValidationResult(
      isValid: isValid,
      issues: issues,
      summary: summary,
    );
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

  /// Pre-cache all route segments for stop completion optimization
  void _preCacheRouteSegments(Location origin, List<Stop> stops) async {
    final allPoints = [
      origin,
      ...stops.map((stop) => Location(latitude: stop.latitude, longitude: stop.longitude))
    ];
    
    // Cache each segment asynchronously (don't await to avoid blocking UI)
    for (int i = 0; i < allPoints.length - 1; i++) {
      final segmentOrigin = allPoints[i];
      final segmentDestination = allPoints[i + 1];
      final stopIndex = i;
      
      // Check if already cached
      if (_routeCache.getCachedSegment(segmentOrigin, segmentDestination, stopIndex) != null) {
        continue;
      }
      
      // Cache in background
      _googleMapsDataSource.getDirections(
        origin: segmentOrigin,
        destination: segmentDestination,
        waypoints: [],
      ).then((route) {
        _routeCache.cacheSegment(segmentOrigin, segmentDestination, stopIndex, route);
      }).catchError((error) {
        // Silent error handling
      });
    }
  }

  @override
  Future<void> close() async {
    await _cleanup(null);
    // Cleanup route-based navigation services
    _progressTracker.dispose();
    _instructionManager.dispose();
    _routeCache.clearCache();

    // Cleanup existing resources
    _locationSubscription?.cancel();
    _offRouteCheckTimer?.cancel();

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

      logD('🔄 REROUTE: Using segmented route calculation for rerouting');
      logD('🔍 REROUTE TRIGGER - Current location: ${event.currentLocation.latitude.toStringAsFixed(4)},${event.currentLocation.longitude.toStringAsFixed(4)}');
      logD('🔍 REROUTE TRIGGER - Destination: ${event.destination.latitude.toStringAsFixed(4)},${event.destination.longitude.toStringAsFixed(4)}');
      
      final remainingStops = _getRemainingStops(currentState);
      
      if (remainingStops.isEmpty) {
        logD('⚠️ No remaining stops for rerouting');
        emit(currentState.copyWith(isRerouting: false));
        return;
      }
      
      // Use the same segmented approach for rerouting
      final rerouteSegments = await _calculateSegmentedRoute(
        event.currentLocation,
        remainingStops,
        currentState.currentStopIndex,
      );
      
      _currentRoute = rerouteSegments;

      // Validate reroute quality
      final routeValidation = _validateRoute(rerouteSegments, remainingStops);
      if (!routeValidation.isValid) {
        logD('⚠️ Reroute validation failed: ${routeValidation.issues.join(", ")}');
        // Continue with invalid route rather than failing completely
      } else {
        logD('✅ Reroute validation passed: ${routeValidation.summary}');
      }

      // Log reroute details
      logD('✅ Segmented reroute calculated: ${rerouteSegments.summary}');
      logD('🛣️ Reroute polyline points: ${rerouteSegments.polylinePoints.length}');
      logD('🆕 Reroute navigation steps: ${rerouteSegments.steps.length}');

      // Convert route to polyline points
      final polylinePoints = rerouteSegments.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();

      // Convert detailed Google Directions API steps to navigation instructions
      final newInstructions = _convertToNavigationInstructions(rerouteSegments.steps);
      
      // Log first instruction of new route
      if (newInstructions.isNotEmpty) {
        logD('🆕 First reroute instruction: "${newInstructions.first.instruction}"');
      } else {
        logD('⚠️ No reroute instructions generated');
      }

      emit(currentState.copyWith(
        polylinePoints: polylinePoints,
        isRerouting: false,
        navigationInstructions: newInstructions,
      ));
      
      logD('✅ Segmented reroute completed successfully');
    } catch (e) {
      logE('❌ Segmented reroute failed: $e');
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
    
    logD('🛑 Remaining stops calculation:');
    logD('   Current stop index: ${state.currentStopIndex}');
    logD('   Total stops: ${state.rideDetail.stops.length}');
    logD('   Remaining stops: ${remainingStops.length}');
    
    // Log each remaining stop for debugging
    for (int i = 0; i < remainingStops.length; i++) {
      final actualStopIndex = state.currentStopIndex + i;
      final stop = remainingStops[i];
      final stopName = actualStopIndex < state.rideDetail.stops.length 
          ? state.rideDetail.stops[actualStopIndex].name 
          : 'Unknown';
      logD('   Stop ${actualStopIndex} ($stopName): ${stop.latitude.toStringAsFixed(4)}, ${stop.longitude.toStringAsFixed(4)}');
    }
    
    if (remainingStops.isEmpty) {
      logD('⚠️ Warning: No remaining stops found');
    }
    
    return remainingStops;
  }

  List<NavigationInstruction> _convertToNavigationInstructions(
      List<NavigationDirection> steps) {
    logD('🧭 Converting ${steps.length} detailed navigation steps from Google Directions API');
    
    // Convert NavigationDirections to NavigationInstructions with cumulative distances
    double cumulativeDistance = 0.0;
    final instructions = <NavigationInstruction>[];
    
    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      
      // Enhanced instruction formatting for better readability
      final formattedInstruction = _formatNavigationInstruction(step);

      // Use cumulative distance for route-based positioning
      instructions.add(NavigationInstruction(
        instruction: formattedInstruction,
        direction: step.maneuver,
        distanceInMeters: cumulativeDistance, // Cumulative distance from start
        timeToInstruction: Duration(seconds: step.duration),
        maneuver: _mapManeuver(step.maneuver),
      ));
      
      // Add this step's distance to cumulative total for next instruction
      cumulativeDistance += step.distance;
      
      logD('🧭 Instruction ${i + 1}: "${formattedInstruction}" at ${cumulativeDistance.round()}m cumulative');
    }
    
    return instructions;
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
  
  // @override
  // Future<void> close() async {
  //
  //   return super.close();
  // }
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

class RouteValidationResult {
  final bool isValid;
  final List<String> issues;
  final String summary;

  const RouteValidationResult({
    required this.isValid,
    required this.issues,
    required this.summary,
  });
}
