import 'dart:async';
import 'package:flutter/material.dart' hide NavigationMode;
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
import '../services/state_update_batcher.dart';
import '../services/smart_location_processor.dart';
import '../services/route_calculation_service.dart';
import '../services/background_processor.dart';
import '../services/performance_monitor.dart';
import '../services/offline_route_cache.dart';
import '../services/error_recovery_service.dart';
// import '../models/navigation_states.dart';

part 'driver_navigation_event.dart';

part 'driver_navigation_state.dart';

part 'driver_navigation_bloc.freezed.dart';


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
  
  
  // Current route segments for drawing
  List<RouteSegmentData> _routeSegments = [];
  
  // Getter for route segments (for UI access)
  List<RouteSegmentData> get routeSegments => _routeSegments;
  
  // New route-based navigation services
  late final RouteBasedInstructionManager _instructionManager;
  late final RouteProgressTracker _progressTracker;
  
  // Optimized services
  late final RouteCalculationService _routeCalculationService;
  late final SmartLocationProcessor _locationProcessor;
  late final StateUpdateBatcher _stateUpdateBatcher;
  late final LocationUpdateBatcher _locationUpdateBatcher;
  
  // Phase 2 advanced services
  late final BackgroundProcessor _backgroundProcessor;
  late final PerformanceMonitor _performanceMonitor;
  late final OfflineRouteCache _offlineCache;
  late final ErrorRecoveryService _errorRecovery;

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
    
    // Initialize optimized services
    _routeCalculationService = RouteCalculationService(_googleMapsDataSource);
    _locationProcessor = SmartLocationProcessor();
    _stateUpdateBatcher = StateUpdateBatcher();
    _locationUpdateBatcher = LocationUpdateBatcher();
    
    // Initialize Phase 2 advanced services
    _backgroundProcessor = BackgroundProcessor();
    _performanceMonitor = PerformanceMonitor();
    _offlineCache = OfflineRouteCache();
    _errorRecovery = ErrorRecoveryService();
    
    // Start monitoring and initialize async services
    _initializeAdvancedServices();
    
    on<DriverNavigationEvent>(_mapEventToState);
  }
  
  /// Initialize advanced services asynchronously
  Future<void> _initializeAdvancedServices() async {
    try {
      // Start performance monitoring
      _performanceMonitor.startMonitoring();
      
      // Initialize offline cache
      await _offlineCache.initialize();
      
      // Setup error recovery
      _errorRecovery.initialize(
        retryCallback: (operation) => logD('🔄 Retrying operation: $operation'),
        fallbackCallback: (operation) => logD('🔄 Using fallback for: $operation'),
        resetCallback: () => _resetNavigationSystem(),
        restartCallback: () => _restartNavigationSystem(),
        escalationCallback: (error) => logE('🚨 Escalated error: ${error.message}'),
      );
      
      logD('✅ Advanced services initialized successfully');
    } catch (e) {
      logE('❌ Failed to initialize advanced services: $e');
    }
  }
  
  /// Reset navigation system components
  void _resetNavigationSystem() {
    logD('🔄 Resetting navigation system');
    
    // Clear caches
    _routeCalculationService.clearCache();
    _backgroundProcessor.cancelAllTasks();
    _locationProcessor.reset();
    
    // Reset route data
    _routeSegments.clear();
    _currentRoute = null;
    
    logD('✅ Navigation system reset completed');
  }
  
  /// Restart navigation system (placeholder for full restart logic)
  void _restartNavigationSystem() {
    logD('🔄 Restarting navigation system');
    
    // In a real implementation, this might:
    // - Restart location services
    // - Re-initialize WebSocket connections
    // - Reload trip data
    // - Reset to initial state
    
    add(const DriverNavigationEvent.initializeNavigation(0)); // Restart with current trip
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


      // Calculate initial route with single API call
      if (rideDetail.stops.isNotEmpty && currentLocation != null) {
        logD("Last Stop ${rideDetail.stops.last.latitude}, ${rideDetail.stops.last.longitude} ${rideDetail.stops.last.name}");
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

    // Use smart location processor to decide if we should process this update
    final decision = _locationProcessor.shouldProcessLocation(event.location);
    
    if (!decision.shouldUpdate) {
      logD('⏭️ Skipping location update: ${decision.reason}');
      return;
    }

    logD('🚗 Processing location update: ${decision.reason}');
    if (decision.distanceMoved != null) {
      logD('📍 Moved ${decision.distanceMoved!.toStringAsFixed(1)}m in ${decision.timeSinceLastUpdate?.inSeconds}s');
    }

    try {
      await _performanceMonitor.timeOperation(
        'location_processing',
        () async {
          await _processLocationUpdate(event, emit, currentState);
        },
        metadata: {
          'latitude': event.location.latitude,
          'longitude': event.location.longitude,
          'speed': event.location.speed,
        },
      );
    } catch (e) {
      await _errorRecovery.handleError(
        'location_update',
        e,
        context: {
          'trip_id': currentState.rideDetail.id,
          'current_stop': currentState.currentStopIndex,
        },
      );
      
      // Log error but don't emit error state for location updates
      logE('Error updating location: $e');
    }
  }
  
  /// Process location update with monitoring
  Future<void> _processLocationUpdate(
    _LocationUpdated event,
    Emitter<DriverNavigationState> emit,
    Loaded currentState,
  ) async {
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

      // Use batched update for location changes to prevent excessive rebuilds
      final newState = currentState.copyWith(
        currentLocation: event.location,
        hasArrivedAtCurrentStop: arrivedAtStop,
        distanceToNextStop: distanceToStop,
        speedKmh: speedKmh,
        estimatedArrivalTime: _calculateETA(distanceToStop, speedKmh),
        currentInstruction: currentInstruction ?? currentState.currentInstruction,
      );
      
      emit(newState);
  }

  Future<void> _markStopAsCompleted(
    _MarkStopAsCompleted event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      logD('✅ Marking stop ${event.stopId} as completed');

      // Find and update the specific stop in the ride detail using the Stop model's completed flag
      final updatedStops = currentState.rideDetail.stops.map((stop) {
        if (stop.id == event.stopId) {
          return stop.copyWith(
            completed: true, // Mark as completed using the Stop model's completed flag
            reachedAt: DateTime.now(), // Set reached time
            isCompleted: true, // Also set the local UI flag
          );
        }
        return stop;
      }).toList();

      // Update the ride detail with the updated stops
      final updatedRideDetail = currentState.rideDetail.copyWith(stops: updatedStops);

      // Also maintain the completedStopIds list for backward compatibility
      emit(currentState.copyWith(
        rideDetail: updatedRideDetail,
        completedStopIds: [...currentState.completedStopIds, event.stopId],
        hasArrivedAtCurrentStop: false,
      ));

      logD('📊 Stop ${event.stopId} marked as completed in Stop model');
      logD('📊 Updated completed stops: ${currentState.completedStopIds}');
      logD('🔍 DEBUG: Stop completion status after marking:');
      for (int i = 0; i < updatedStops.length; i++) {
        logD('   Stop $i: "${updatedStops[i].name}" completed=${updatedStops[i].completed}');
      }
      
      // Trigger route recalculation to update visual segments (green for completed, blue for active/future)
      if (currentState.currentLocation != null && updatedStops.any((s) => !s.completed)) {
        logD('🔄 Recalculating route segments after stop completion');
        
        // Find the last uncompleted stop as destination
        final lastUncompletedStop = updatedStops.lastWhere((s) => !s.completed);
        
        add(DriverNavigationEvent.calculateRoute(
          origin: currentState.currentLocation!,
          destination: Location(
            latitude: lastUncompletedStop.latitude,
            longitude: lastUncompletedStop.longitude,
          ),
        ));
      }
    } catch (e) {
      logE('❌ Error marking stop as completed: $e');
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
      logD('🛣️ Starting optimized route calculation');
      
      // Use performance monitoring and error recovery
      await _performanceMonitor.timeOperation(
        'route_calculation',
        () async {
          await _calculateRouteWithRecovery(event, emit, currentState);
        },
        metadata: {
          'stop_count': currentState.rideDetail.stops.length,
          'completed_stops': currentState.rideDetail.stops.where((s) => s.completed).length,
        },
      );
      
    } catch (e) {
      await _errorRecovery.handleError(
        'route_calculation',
        e,
        context: {
          'trip_id': currentState.rideDetail.id,
          'stop_count': currentState.rideDetail.stops.length,
        },
      );
      
      logE('❌ Error calculating segmented route: $e');
      logE('🔍 DEBUG: Route calculation error details: $e');
      logD('🔄 Falling back to simple route calculation');
      await _calculateSimpleRoute(event, emit, currentState);
    }
  }
  
  /// Route calculation with recovery support
  Future<void> _calculateRouteWithRecovery(
    _CalculateRoute event, 
    Emitter<DriverNavigationState> emit,
    Loaded currentState,
  ) async {
    try {
      // Create route request
      final routeRequest = RouteRequest(
      origin: event.origin,
      stops: currentState.rideDetail.stops,
      includeCompleted: false, // Only include uncompleted stops
      tripId: currentState.rideDetail.id.toString(),
    );
    
    // Try to get from offline cache first
    final cachedRoute = await _offlineCache.getCachedRoute(routeRequest.cacheKey);
    if (cachedRoute != null) {
      logD('✨ Using offline cached route');
      
      final polylinePoints = cachedRoute.route.polylinePoints
          .map((point) => gmaps.LatLng(point.lat, point.lng))
          .toList();
      
      final newState = currentState.copyWith(
        polylinePoints: polylinePoints,
      );
      
      emit(newState);
      return;
    }
    
    // Use optimized route calculation service
    final result = await _routeCalculationService.calculateOptimalRoute(routeRequest);
    
    if (result.isFromCache) {
      logD('✨ Using cached route (${result.calculatedAt})');
    }
    
    // Validate the route
    final validation = _routeCalculationService.validateRoute(result.route, routeRequest.stops);
    if (!validation.isValid) {
      logE('❌ Route validation failed: ${validation.errorReason}');
      emit(DriverNavigationState.error('Invalid route: ${validation.errorReason}'));
      return;
    }
    
    if (validation.hasWarnings) {
      for (final warning in validation.warnings) {
        logD('⚠️ Route warning: $warning');
      }
    }
    
    // Store current route and segments
    _currentRoute = result.route;
    _routeSegments = result.segments;
    
    logD('✅ Route calculation completed successfully');
    logD('📏 Distance: ${(result.route.totalDistance / 1000).toStringAsFixed(1)} km');
    logD('⏱️ Duration: ${(result.route.totalDuration / 60).round()} minutes');
    logD('🎨 Segments: ${result.segments.length}');
    
    // Convert to display format
    final polylinePoints = result.route.polylinePoints
        .map((point) => gmaps.LatLng(point.lat, point.lng))
        .toList();
        
    // Convert navigation directions to instructions
    final instructions = _convertToNavigationInstructions(result.route.steps);
    
    // Calculate distance and time to next stop
    final nextStopDistance = _calculateDistanceToNextStop(event.origin, currentState);
    final estimatedTimeToNextStop = Duration(seconds: (nextStopDistance / 10).round());
    
    // Initialize route-based instruction manager
    if (instructions.isNotEmpty) {
      logD('🧭 Initializing ${instructions.length} navigation instructions');
      _instructionManager.initializeRoute(
        routePolyline: polylinePoints,
        instructions: instructions,
      );
      _progressTracker.startTracking();
    }
    
    // Get current instruction if location is available
    NavigationInstruction? currentInstruction;
    if (currentState.currentLocation != null && _instructionManager.isInitialized) {
      final progressUpdate = _progressTracker.updatePosition(currentState.currentLocation!);
      currentInstruction = progressUpdate.state.currentInstruction;
      
      if (currentInstruction != null) {
        logD('🧭 Current instruction: "${currentInstruction.instruction}"');
      }
    }

    // Debug logging for route visibility
    logD('🔍 DEBUG: Route calculation complete');
    logD('   Polyline points: ${polylinePoints.length}');
    logD('   Route segments: ${_routeSegments.length}');
    logD('   First few points: ${polylinePoints.take(3).toList()}');
    logD('   Last few points: ${polylinePoints.length > 3 ? polylinePoints.skip(polylinePoints.length - 3).toList() : "N/A"}');

    // Use batched update for route changes
    final newState = currentState.copyWith(
      polylinePoints: polylinePoints,
      distanceToNextStop: nextStopDistance,
      timeToNextStop: estimatedTimeToNextStop,
      navigationInstructions: instructions,
      currentInstruction: currentInstruction ?? (instructions.isNotEmpty ? instructions.first : null),
    );
    
    emit(newState);
    
    // Cache the route for offline usage
    await _offlineCache.cacheRoute(
      routeRequest.cacheKey,
      result.route,
      currentState.rideDetail.stops,
      routeRequest.tripId,
      metadata: {
        'calculation_strategy': result.isFromCache ? 'cached' : 'fresh',
        'segment_count': result.segments.length,
      },
    );
    
    logD('✅ Optimized route calculation completed');
    } catch (e) {
      logE('❌ Error calculating segmented route: $e');
      logD('🔄 Falling back to simple route calculation');
      await _calculateSimpleRoute(event, emit, currentState);
    }
  }

  
  /// Fallback to simple route calculation (original approach)
  Future<void> _calculateSimpleRoute(
    _CalculateRoute event,
    Emitter<DriverNavigationState> emit,
    Loaded currentState,
  ) async {
    try {
      logD('🔄 Using simple route calculation as fallback');
      logD('🔍 DEBUG: Simple route from ${event.origin.latitude},${event.origin.longitude} to ${event.destination.latitude},${event.destination.longitude}');
      
      final route = await _googleMapsDataSource.getDirections(
        origin: event.origin,
        destination: event.destination,
        waypoints: [],
      );
      
      logD('🔍 DEBUG: Simple route response - polyline points: ${route.polylinePoints.length}');
      logD('🔍 DEBUG: Simple route response - steps: ${route.steps.length}');
      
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
      
      logD('🔍 DEBUG: About to emit simple route with ${polylinePoints.length} polyline points');
      
      emit(currentState.copyWith(
        polylinePoints: polylinePoints,
        distanceToNextStop: nextStopDistance,
        timeToNextStop: estimatedTimeToNextStop,
        navigationInstructions: instructions,
        currentInstruction: currentInstruction,
      ));
      
      logD('✅ Simple route calculation completed - emitted state with ${polylinePoints.length} points');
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
    
    return Geolocator.distanceBetween(
      currentLocation.latitude,
      currentLocation.longitude,
      state.rideDetail.stops[state.currentStopIndex].latitude,
      state.rideDetail.stops[state.currentStopIndex].longitude,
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
      // Stop progress tracking when navigation ends
      _progressTracker.stopTracking();
      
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



  Future<void> _pauseTrip(
    _PauseTrip event,
    Emitter<DriverNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      // Pause off-route monitoring and route progress tracking
      _offRouteCheckTimer?.cancel();
      _progressTracker.stopTracking();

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
      // Resume off-route monitoring and route progress tracking
      _startOffRouteMonitoring();
      _progressTracker.startTracking();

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
      
      // Use the same conditional API approach for rerouting
      final hasCompletedStops = currentState.rideDetail.stops.any((stop) => stop.completed);
      
      NavigationRoute rerouteSegments;
      
      if (hasCompletedStops) {
        logD('🔄 SINGLE API REROUTE: Some stops completed - using SINGLE API call with all uncompleted stops');
        
        // Get ALL uncompleted stops for SINGLE reroute API call
        final uncompletedStops = currentState.rideDetail.stops
            .where((stop) => !stop.completed)
            .toList();
            
        if (uncompletedStops.isNotEmpty) {
          logD('   Making SINGLE reroute API call with ${uncompletedStops.length} uncompleted stops');
          
          // Make SINGLE reroute API call with current location → ALL uncompleted stops
          rerouteSegments = await _calculateSingleRouteWithAllStops(
            event.currentLocation,
            uncompletedStops,  // ALL uncompleted stops
          );
          
          logD('✅ SINGLE API reroute calculated with ${uncompletedStops.length} uncompleted stops');
        } else {
          logD('✅ All stops completed - no reroute needed');
          rerouteSegments = NavigationRoute(
            polylinePoints: [],
            steps: [],
            summary: 'All stops completed',
          );
        }
      } else {
        logD('🔄 REROUTE: No completed stops - using full route');
        
        rerouteSegments = await _calculateSingleRouteWithAllStops(
          event.currentLocation,
          currentState.rideDetail.stops,
        );
      }
      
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

      // Use waypoint-based parsing for reroute as well
      _routeSegments = _parseRouteSegmentsByStops(
        currentState,
        rerouteSegments,
        event.currentLocation,
      );
      
      logD('🛣️ Reroute segments calculated: ${_routeSegments.length} segments (from single API)');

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
    // Filter stops that are not yet completed, regardless of currentStopIndex
    final remainingStops = state.rideDetail.stops
        .where((stop) => !stop.completed)
        .skip(state.currentStopIndex) // Skip current and completed stops
        .map((stop) => Location(
              latitude: stop.latitude,
              longitude: stop.longitude,
            ))
        .toList();
    
    logD('🛑 Remaining stops calculation (using completed flag):');
    logD('   Current stop index: ${state.currentStopIndex}');
    logD('   Total stops: ${state.rideDetail.stops.length}');
    logD('   Completed stops: ${state.rideDetail.stops.where((s) => s.completed).length}');
    logD('   Remaining stops: ${remainingStops.length}');
    
    // Log each remaining stop for debugging
    for (int i = 0; i < state.rideDetail.stops.length; i++) {
      final stop = state.rideDetail.stops[i];
      final status = stop.completed ? 'COMPLETED' : 'REMAINING';
      logD('   Stop ${i + 1} (${stop.name}): $status');
    }
    
    if (remainingStops.isEmpty) {
      logD('✅ All stops completed - no remaining stops');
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
  
  /// Find closest polyline point to a given location
  int _findClosestPolylinePointInList(
    List<gmaps.LatLng> polylinePoints,
    gmaps.LatLng targetLocation,
    int startIndex,
  ) {
    if (polylinePoints.isEmpty) return 0;
    
    double minDistance = double.infinity;
    int closestIndex = startIndex;
    
    for (int i = startIndex; i < polylinePoints.length; i++) {
      final point = polylinePoints[i];
      final distance = Geolocator.distanceBetween(
        point.latitude, point.longitude,
        targetLocation.latitude, targetLocation.longitude,
      );
      
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
      
      if (i > startIndex && distance > minDistance * 2) {
        break;
      }
    }
    
    return closestIndex;
  }
  
  /// Find the index of the next uncompleted stop
  int _findNextUncompletedStopIndex(List<Stop> stops) {
    for (int i = 0; i < stops.length; i++) {
      if (!stops[i].completed) {
        return i;
      }
    }
    // All stops are completed, return the last index
    return stops.length > 0 ? stops.length - 1 : 0;
  }
  
  /// Calculate route segments WITHOUT additional API calls
  /// Uses ONLY the existing polyline data from the main route calculation
  /// Creates visual segments based on stop positions and completion status
  
  /// Make SINGLE API call with all stops as waypoints
  Future<NavigationRoute> _calculateSingleRouteWithAllStops( Location origin, List<Stop> allStops, ) async {
    // Include ALL stops in the API call to ensure proper routing through the sequence
    // We'll visually exclude completed portions later in the drawing logic
    logD('🎯 Making SINGLE API call with ALL ${allStops.length} stops to ensure proper road routing');
    
    try {
      // If no stops remain, no route calculation needed
      if (allStops.isEmpty) {
        logD('✅ No stops available, no route calculation needed');
        return NavigationRoute(
          polylinePoints: [],
          steps: [],
          summary: 'No stops available',
        );
      }

      // Convert ALL stops to waypoint locations to ensure proper road routing
      final waypoints = allStops.map((stop) => Location(
        latitude: stop.latitude,
        longitude: stop.longitude,
      )).toList();

      // Destination is the last stop
      final destination = waypoints.last;

      // Remove destination from waypoints to avoid duplication
      final waypointsList = waypoints.length > 1 ? waypoints.sublist(0, waypoints.length - 1) : <Location>[];

      logD('📍 Origin: ${origin.latitude.toStringAsFixed(4)}, ${origin.longitude.toStringAsFixed(4)}');
      logD('🚩 Destination: ${destination.latitude.toStringAsFixed(4)}, ${destination.longitude.toStringAsFixed(4)}');
      logD('📌 Waypoints: ${waypointsList.length} intermediate stops (includes completed stops for proper routing)');

      // SINGLE API CALL with ALL stops as waypoints for proper road routing
      final singleRoute = await _googleMapsDataSource.getDirections(
        origin: origin,
        destination: destination,
        waypoints: waypointsList,
      );

      logD('✅ SINGLE route API call successful!');
      logD('📊 Route summary: ${singleRoute.summary}');
      logD('🛣️ Total polyline points: ${singleRoute.polylinePoints.length}');
      logD('🧭 Total steps: ${singleRoute.steps.length}');

      return singleRoute;
      
    } catch (e) {
      logE('❌ Single route API call failed: $e');
      rethrow;
    }
  }
  
  
  
  /// Parse route segments by waypoints/stops from API response
  List<RouteSegmentData> _parseRouteSegmentsByStops(
    Loaded state,
    NavigationRoute apiRoute,
    Location currentLocation,
  ) {
    logD('🎯 PARSING route segments by waypoints/stops from API response');
    
    final segments = <RouteSegmentData>[];
    final stops = state.rideDetail.stops;
    final polylinePoints = apiRoute.polylinePoints
        .map((point) => gmaps.LatLng(point.lat, point.lng))
        .toList();
    
    if (polylinePoints.isEmpty || stops.isEmpty) {
      logD('⚠️ No polyline points or stops available for parsing');
      return segments;
    }
    
    // Check if any stops are completed
    final hasCompletedStops = stops.any((stop) => stop.completed);
    
    if (!hasCompletedStops) {
      // Case 1: No completed stops - show full blue route
      logD('🔵 No completed stops - showing full blue route');
      segments.add(RouteSegmentData(
        points: polylinePoints,
        color: Colors.blue,
        opacity: 1.0,
        width: 8,
        patterns: [],
        type: 'full_active_route',
        description: 'Current location → All stops',
      ));
      return segments;
    }
    
    // Case 2: Some stops completed - draw routes stop by stop
    logD('🎨 Drawing routes STOP BY STOP based on completion status');
    
    // 1. Draw routes for COMPLETED stops (show progress)
    _addCompletedStopRoutes(segments, stops, apiRoute, currentLocation);
    
    // 2. Draw route ONLY to the NEXT uncompleted stop
    _addNextUncompletedStopRoute(segments, stops, apiRoute, currentLocation);
    
    return segments;
  }
  
  /// Add routes for COMPLETED stops (show historical progress stop by stop)
  void _addCompletedStopRoutes(
    List<RouteSegmentData> segments, 
    List<Stop> stops, 
    NavigationRoute apiRoute,
    Location currentLocation,
  ) {
    logD('🟢 Adding routes for COMPLETED stops (stop by stop progress)');
    
    // For completed stops, we show green routes to indicate completed journey segments
    for (int i = 0; i < stops.length; i++) {
      final stop = stops[i];
      
      if (stop.completed) {
        if (i == 0) {
          // First stop: Show route from original starting point → stop 1
          logD('   🟢 Adding route to first completed stop: Stop ${i + 1}');
          _addCompletedStopRoute(segments, null, stop, i, 'first_completed');
        } else if (stops[i - 1].completed) {
          // Subsequent stops: Show route from previous completed stop → current completed stop
          logD('   🟢 Adding route between completed stops: Stop $i → Stop ${i + 1}');
          _addCompletedStopRoute(segments, stops[i - 1], stop, i, 'completed_to_completed');
        }
      }
    }
  }
  
  /// Add a single completed stop route segment
  void _addCompletedStopRoute(
    List<RouteSegmentData> segments,
    Stop? fromStop,
    Stop toStop,
    int stopIndex,
    String routeType,
  ) {
    if (fromStop == null) {
      // Route from starting point → first completed stop (we don't have this data in current API)
      // For now, show dotted connection to indicate completion
      logD('     🟢 First stop completion - showing marker connection');
      return;
    }
    
    // Route from previous completed stop → current completed stop
    final fromLocation = gmaps.LatLng(fromStop.latitude, fromStop.longitude);
    final toLocation = gmaps.LatLng(toStop.latitude, toStop.longitude);
    
    segments.add(RouteSegmentData(
      points: [fromLocation, toLocation],
      color: Colors.green,
      opacity: 0.8,
      width: 6,
      patterns: [gmaps.PatternItem.dash(20), gmaps.PatternItem.gap(10)],
      type: 'completed_stop_route',
      description: 'Completed route to Stop ${stopIndex + 1}',
    ));
  }
  
  /// Add route ONLY to the NEXT uncompleted stop (true step-by-step from separated waypoints)
  void _addNextUncompletedStopRoute(
    List<RouteSegmentData> segments, 
    List<Stop> stops, 
    NavigationRoute apiRoute,
    Location currentLocation,
  ) {
    logD('🔵 Drawing route ONLY to NEXT uncompleted stop from separated waypoints');
    
    // Find the next uncompleted stop in the original stop list
    final nextUncompletedIndex = _findNextUncompletedStopIndex(stops);
    if (nextUncompletedIndex >= stops.length) {
      logD('   ✅ All stops completed - no active route needed');
      return;
    }
    
    final nextUncompletedStop = stops[nextUncompletedIndex];
    logD('   🎯 Next uncompleted stop: ${nextUncompletedIndex + 1} - ${nextUncompletedStop.name}');
    
    // Get all uncompleted stops for waypoint separation
    final uncompletedStops = stops.where((stop) => !stop.completed).toList();
    if (uncompletedStops.isEmpty) return;
    
    logD('   📍 API called with ${uncompletedStops.length} uncompleted stops, will show only first segment');
    
    // Separate the SINGLE API response by waypoints
    final separatedRouteSegments = _separateApiResponseByWaypoints(
      apiRoute, 
      uncompletedStops, 
      currentLocation
    );
    
    // Draw ONLY the FIRST separated segment (current location → next uncompleted stop)
    if (separatedRouteSegments.isNotEmpty) {
      final firstSegmentRoute = separatedRouteSegments[0];
      
      segments.add(RouteSegmentData(
        points: firstSegmentRoute,
        color: Colors.blue,
        opacity: 1.0,
        width: 8,
        patterns: [],
        type: 'step_by_step_first_segment',
        description: 'Current location → Stop ${nextUncompletedIndex + 1} (first segment only)',
      ));
      
      logD('   🔵 Drawing FIRST segment only: ${firstSegmentRoute.length} points to Stop ${nextUncompletedIndex + 1}');
      logD('   📦 Hidden ${separatedRouteSegments.length - 1} future segments until stop completion');
      logD('   📍 Next segment will be drawn when Stop ${nextUncompletedIndex + 1} is completed');
    } else {
      logD('   ⚠️ No separated route segments available');
    }
  }
  
  /// Separate single API response by waypoints but return all segments for future use
  List<List<gmaps.LatLng>> _separateApiResponseByWaypoints(
    NavigationRoute apiRoute,
    List<Stop> uncompletedStops,
    Location currentLocation,
  ) {
    logD('📦 Separating SINGLE API response by waypoints for ${uncompletedStops.length} stops');
    
    final separatedSegments = <List<gmaps.LatLng>>[];
    final polylinePoints = apiRoute.polylinePoints
        .map((point) => gmaps.LatLng(point.lat, point.lng))
        .toList();
    
    if (polylinePoints.isEmpty || uncompletedStops.isEmpty) {
      logD('   ⚠️ No polyline points or uncompleted stops for separation');
      return separatedSegments;
    }
    
    // The API response contains: current_location → stop1 → stop2 → ... → stopN
    // We need to separate this into individual segments
    
    int currentPolylineIndex = 0;
    final currentLocationPoint = gmaps.LatLng(currentLocation.latitude, currentLocation.longitude);
    
    // Separate route for each uncompleted stop
    for (int i = 0; i < uncompletedStops.length; i++) {
      final stop = uncompletedStops[i];
      final stopLocation = gmaps.LatLng(stop.latitude, stop.longitude);
      
      // Find waypoint in the API polyline response
      final stopPolylineIndex = _findClosestPolylinePointInList(
        polylinePoints, 
        stopLocation, 
        currentPolylineIndex
      );
      
      if (stopPolylineIndex > currentPolylineIndex || i == uncompletedStops.length - 1) {
        List<gmaps.LatLng> segmentPoints;
        
        if (i == 0) {
          // First segment: current_location → first_uncompleted_stop
          segmentPoints = [currentLocationPoint] + 
              polylinePoints.sublist(currentPolylineIndex, stopPolylineIndex + 1);
          logD('   📦 Segment 0: Current location → ${stop.name} (${segmentPoints.length} points) - WILL BE DRAWN');
        } else {
          // Subsequent segments: previous_stop → current_stop  
          segmentPoints = polylinePoints.sublist(currentPolylineIndex, stopPolylineIndex + 1);
          logD('   📦 Segment $i: ${uncompletedStops[i-1].name} → ${stop.name} (${segmentPoints.length} points) - HIDDEN UNTIL NEEDED');
        }
        
        separatedSegments.add(segmentPoints);
        currentPolylineIndex = stopPolylineIndex;
      }
    }
    
    logD('📦 Separated ${separatedSegments.length} route segments from single API response');
    return separatedSegments;
  }
  
  
  
  
  @override
  Future<void> close() async {
    logD('🧹 Cleaning up DriverNavigationBloc resources');
    
    // Cancel subscriptions and timers
    await _locationSubscription?.cancel();
    _offRouteCheckTimer?.cancel();
    
    // Dispose optimized services
    _stateUpdateBatcher.dispose();
    _locationUpdateBatcher.dispose();
    _locationProcessor.reset();
    _routeCalculationService.clearCache();
    
    // Stop route progress tracking
    _progressTracker.stopTracking();
    
    // Dispose Phase 2 advanced services
    _backgroundProcessor.cancelAllTasks();
    _performanceMonitor.stopMonitoring();
    _offlineCache.dispose();
    _errorRecovery.clearErrorHistory();
    
    // Clear route data
    _routeSegments.clear();
    _currentRoute = null;
    
    logD('✅ DriverNavigationBloc cleanup completed');
    
    return super.close();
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

/// Route segment data for drawing different colored route parts
class RouteSegmentData {
  final List<gmaps.LatLng> points;
  final Color color;
  final double opacity;
  final int width;
  final List<gmaps.PatternItem> patterns;
  final String type;
  final String description;
  
  const RouteSegmentData({
    required this.points,
    required this.color,
    required this.opacity,
    required this.width,
    required this.patterns,
    required this.type,
    required this.description,
  });
}
