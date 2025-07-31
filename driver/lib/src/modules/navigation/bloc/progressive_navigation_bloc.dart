import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import 'package:data/data.dart';
import '../services/progressive_route_manager.dart';

part 'progressive_navigation_event.dart';
part 'progressive_navigation_state.dart';
part 'progressive_navigation_bloc.freezed.dart';

@Injectable()
class ProgressiveNavigationBloc
    extends Bloc<ProgressiveNavigationEvent, ProgressiveNavigationState> with LogMixin {
  final GetRideUseCase _getRideUseCase;
  final StartNavigationUseCase _startNavigationUseCase;
  final StartTripUseCase _startTripUseCase;
  final EndTripUseCase _endTripUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetDeviceLocationStreamUseCase _getDeviceLocationStreamUseCase;
  final DisconnectWebSocketUseCase _disconnectWebSocketUseCase;
  final GoogleMapsDataSource _googleMapsDataSource;
  late final ExceptionMessageMapper exceptionMessageMapper;

  // Progressive Route System
  late final ProgressiveRouteManager _progressiveRouteManager;
  StreamSubscription<Location?>? _locationSubscription;
  
  // Current state
  List<RouteSegment> _routeSegments = [];
  int _currentActiveSegmentIndex = 0;
  gmaps.LatLng? _vehiclePosition;
  Location? _lastKnownLocation;

  ProgressiveNavigationBloc(
    this._getRideUseCase,
    this._startNavigationUseCase,
    this._startTripUseCase,
    this._endTripUseCase,
    this._getCurrentLocationUseCase,
    this._getDeviceLocationStreamUseCase,
    this._disconnectWebSocketUseCase,
    this._googleMapsDataSource,
  ) : super(const ProgressiveNavigationState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    _progressiveRouteManager = ProgressiveRouteManager(_googleMapsDataSource);
    on<ProgressiveNavigationEvent>(_mapEventToState);
  }

  Future<void> _mapEventToState(
    ProgressiveNavigationEvent event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    switch (event) {
      case _InitializeProgressiveNavigation initEvent:
        await _initializeProgressiveNavigation(initEvent, emit);
        break;
      case _StartProgressiveTrip startEvent:
        await _startProgressiveTrip(startEvent, emit);
        break;
      case _UpdateVehicleLocation updateEvent:
        await _updateVehicleLocation(updateEvent, emit);
        break;
      case _CompleteCurrentStop completeEvent:
        await _completeCurrentStop(completeEvent, emit);
        break;
      case _EndProgressiveTrip endEvent:
        await _endProgressiveTrip(endEvent, emit);
        break;
    }
  }

  /// Initialize the progressive navigation system
  Future<void> _initializeProgressiveNavigation(
    _InitializeProgressiveNavigation event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    emit(const ProgressiveNavigationState.loading());

    try {
      logD('🚀 PROGRESSIVE NAVIGATION: Initializing for trip ${event.tripId}');
      
      // Get ride details
      final rideResult = await _getRideUseCase.execute(
        GetRideInput(rideId: event.tripId),
      );
      final rideDetail = rideResult.ride;
      
      // Get current location
      Location? currentLocation;
      try {
        final locationResult = await _getCurrentLocationUseCase.execute(GetCurrentLocationInput());
        currentLocation = locationResult.location;
        logD('📍 Current location: ${currentLocation.latitude}, ${currentLocation.longitude}');
      } catch (e) {
        logE('❌ Failed to get current location: $e');
        emit(ProgressiveNavigationState.error('Failed to get location: $e'));
        return;
      }

      if (rideDetail.stops.isEmpty) {
        emit(const ProgressiveNavigationState.error('No stops found for this trip'));
        return;
      }

      // Initialize progressive route system
      final routeResult = await _progressiveRouteManager.initializeProgressiveRoute(
        currentLocation: currentLocation,
        stops: rideDetail.stops,
      );

      if (!routeResult.success) {
        emit(ProgressiveNavigationState.error(routeResult.error ?? 'Failed to initialize route'));
        return;
      }

      // Update internal state
      _routeSegments = routeResult.routeSegments;
      _currentActiveSegmentIndex = routeResult.activeSegmentIndex;
      _vehiclePosition = gmaps.LatLng(currentLocation.latitude, currentLocation.longitude);
      _lastKnownLocation = currentLocation;

      // Emit loaded state with progressive route data
      emit(ProgressiveNavigationState.loaded(
        rideDetail: rideDetail,
        currentLocation: currentLocation,
        routeSegments: _routeSegments,
        activeSegmentIndex: _currentActiveSegmentIndex,
        polylines: routeResult.polylines,
        markers: routeResult.markers,
        vehiclePosition: _vehiclePosition!,
        totalDistance: routeResult.totalDistance,
        estimatedDuration: routeResult.estimatedDuration,
        isNavigationActive: false,
        vehicleSpeed: 0.0,
        distanceToNextStop: 0.0,
        currentLane: 'center',
      ));

      logD('✅ Progressive navigation initialized with ${_routeSegments.length} segments');

    } catch (e) {
      logE('❌ Error initializing progressive navigation: $e');
      emit(ProgressiveNavigationState.error('Failed to initialize navigation: $e'));
    }
  }

  /// Start the progressive trip
  Future<void> _startProgressiveTrip(
    _StartProgressiveTrip event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;
    emit(currentState.copyWith(isStartingTrip: true));

    try {
      logD('🎬 Starting progressive trip');
      if (currentState.rideDetail.status != 'started') {

        // Start trip
        await _startTripUseCase.execute(StartTripInput(
          tripId: currentState.rideDetail.id,
          startLocation: currentState.currentLocation,
        ));
      } else {
        logD('⚠️ Trip is already started, ignoring start request');
      }
      // Start navigation
      await _startNavigationUseCase.execute(StartNavigationInput(
        tripId: currentState.rideDetail.id,
      ));

      // Update state to active navigation
      emit(currentState.copyWith(
        isNavigationActive: true,
        isStartingTrip: false,
      ));

      // Start location tracking
      _startLocationTracking();

      logD('✅ Progressive trip started successfully');

    } catch (e) {
      logE('❌ Error starting progressive trip: $e');
      emit(currentState.copyWith(isStartingTrip: false));
      emit(ProgressiveNavigationState.error('Failed to start trip: $e'));
    }
  }

  /// Update vehicle location with smooth animation
  Future<void> _updateVehicleLocation(
    _UpdateVehicleLocation event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      logD('🚗 Updating vehicle location: ${event.location.latitude}, ${event.location.longitude}');

      // Calculate speed
      final speedKmh = double.tryParse(event.location.speed ?? '0') ?? 0.0;
      
      // Store last known location
      _lastKnownLocation = event.location;

      // Update vehicle position with smooth animation
      final vehicleResult = await _progressiveRouteManager.updateVehiclePosition(
        newLocation: event.location,
        speedKmh: speedKmh,
      );

      // Update vehicle position
      _vehiclePosition = vehicleResult.position;

      // Calculate distance to next stop
      final nextStop = currentState.rideDetail.stops[_currentActiveSegmentIndex];
      final distanceToStop = Geolocator.distanceBetween(
        event.location.latitude,
        event.location.longitude,
        nextStop.latitude,
        nextStop.longitude,
      );

      // Check if reached current stop
      final reachedStop = vehicleResult.reachedCurrentStop;

      // Emit updated state
      emit(currentState.copyWith(
        currentLocation: event.location,
        vehiclePosition: _vehiclePosition!,
        vehicleSpeed: speedKmh,
        distanceToNextStop: distanceToStop,
        currentLane: vehicleResult.currentLane,
        hasArrivedAtCurrentStop: reachedStop,
      ));

      // Auto-complete stop if reached
      if (reachedStop && !currentState.hasArrivedAtCurrentStop) {
        logD('🎯 Vehicle reached stop ${_currentActiveSegmentIndex + 1}');
        // Note: Don't auto-complete, let user manually complete for confirmation
      }

    } catch (e) {
      logE('❌ Error updating vehicle location: $e');
      // Don't emit error state for location updates, just log
    }
  }

  /// Complete current stop and activate next route segment
  Future<void> _completeCurrentStop(
    _CompleteCurrentStop event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    // Check if navigation is active
    if (!currentState.isNavigationActive) {
      logE('⚠️ Cannot complete stop - navigation is not active');
      emit(ProgressiveNavigationState.error('Trip must be started before completing stops'));
      return;
    }

    // Check if all stops are already completed
    if (currentState.allStopsCompleted) {
      logD('⚠️ All stops are already completed');
      return;
    }

    try {
      logD('✅ Completing stop ${_currentActiveSegmentIndex + 1}');

      // Complete stop in progressive route manager
      final routeResult = await _progressiveRouteManager.completeCurrentStop();

      if (!routeResult.success) {
        emit(ProgressiveNavigationState.error(routeResult.error ?? 'Failed to complete stop'));
        return;
      }

      // Update internal state
      _routeSegments = routeResult.routeSegments;
      _currentActiveSegmentIndex = routeResult.activeSegmentIndex;

      // Check if all stops completed
      final allStopsCompleted = _currentActiveSegmentIndex >= currentState.rideDetail.stops.length;

      if (allStopsCompleted) {
        logD('🏁 All stops completed!');
        emit(currentState.copyWith(
          routeSegments: _routeSegments,
          activeSegmentIndex: _currentActiveSegmentIndex,
          polylines: routeResult.polylines,
          markers: routeResult.markers,
          hasArrivedAtCurrentStop: false,
          allStopsCompleted: true,
        ));
      } else {
        // Activate next segment
        emit(currentState.copyWith(
          routeSegments: _routeSegments,
          activeSegmentIndex: _currentActiveSegmentIndex,
          polylines: routeResult.polylines,
          markers: routeResult.markers,
          hasArrivedAtCurrentStop: false,
        ));

        logD('🎯 Activated next segment: ${_currentActiveSegmentIndex + 1}');
      }

    } catch (e) {
      logE('❌ Error completing stop: $e');
      emit(ProgressiveNavigationState.error('Failed to complete stop: $e'));
    }
  }

  /// End the progressive trip
  Future<void> _endProgressiveTrip(
    _EndProgressiveTrip event,
    Emitter<ProgressiveNavigationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    // Check if navigation is active
    if (!currentState.isNavigationActive) {
      logD('⚠️ Cannot end trip - navigation is not active');
      return;
    }

    try {
      logD('🏁 Ending progressive trip');

      // End trip
      await _endTripUseCase.execute(EndTripInput(
        tripId: currentState.rideDetail.id,
        endLocation: currentState.currentLocation,
      ));

      // Cleanup
      await _cleanup(currentState.rideDetail.id);

      emit(currentState.copyWith(isNavigationActive: false));

      logD('✅ Progressive trip ended successfully');

    } catch (e) {
      logE('❌ Error ending progressive trip: $e');
      emit(ProgressiveNavigationState.error('Failed to end trip: $e'));
    }
  }

  /// Start location tracking
  void _startLocationTracking() {
    logD('📍 Starting progressive location tracking');
    _locationSubscription?.cancel();

    final currentState = state;
    if (currentState is! Loaded) return;

    try {
      final locationStream = _getDeviceLocationStreamUseCase.execute(
        GetDeviceLocationStreamInput(tripId: currentState.rideDetail.id),
      );

      _locationSubscription = locationStream.listen(
        (location) {
          if (location != null) {
            add(ProgressiveNavigationEvent.updateVehicleLocation(location: location));
          }
        },
        onError: (error) {
          logE('📍 Location tracking error: $error');
        },
      );

      logD('✅ Progressive location tracking started');
    } catch (e) {
      logE('❌ Failed to start progressive location tracking: $e');
    }
  }

  /// Cleanup resources
  Future<void> _cleanup(int? tripId) async {
    await _locationSubscription?.cancel();
    _progressiveRouteManager.dispose();
    
    // Reset internal state
    _routeSegments.clear();
    _currentActiveSegmentIndex = 0;
    _vehiclePosition = null;
    _lastKnownLocation = null;
    
    if (tripId != null) {
      await _disconnectWebSocketUseCase.execute(
        DisconnectWebSocketInput(tripId: tripId),
      );
    }
    
    logD('🧹 Progressive navigation cleanup completed');
  }

  @override
  Future<void> close() async {
    await _cleanup(null);
    return super.close();
  }
}