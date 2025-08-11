import 'dart:async';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import '../model/navigation_instruction.dart';
import 'route_based_instruction_manager.dart';

/// Advanced route progress tracker that monitors vehicle movement along route
/// and provides detailed analytics for navigation optimization
class RouteProgressTracker with LogMixin {
  final RouteBasedInstructionManager _instructionManager;
  
  // Progress tracking state
  RouteProgressState _currentState = RouteProgressState.initial();
  Timer? _progressUpdateTimer;
  
  // Analytics and performance tracking
  final List<RouteProgressSnapshot> _progressHistory = [];
  DateTime? _routeStartTime;
  double _totalDistanceTraveled = 0.0;
  
  // Configuration
  static const Duration _updateInterval = Duration(seconds: 10); // Reduced frequency
  static const int _maxHistoryLength = 100; // Keep last 100 snapshots
  static const double _minMovementThreshold = 5.0; // 5m minimum movement to update
  
  RouteProgressTracker(this._instructionManager);
  
  /// Start tracking route progress
  void startTracking() {
    if (_progressUpdateTimer?.isActive == true) {
      _progressUpdateTimer?.cancel();
    }
    
    _routeStartTime = DateTime.now();
    _totalDistanceTraveled = 0.0;
    _progressHistory.clear();
    
    _progressUpdateTimer = Timer.periodic(_updateInterval, (_) => _updateProgressAnalytics());
    
    logD('🚀 Route progress tracking started');
  }
  
  /// Stop tracking route progress
  void stopTracking() {
    _progressUpdateTimer?.cancel();
    _progressUpdateTimer = null;
    
    final duration = _routeStartTime != null 
        ? DateTime.now().difference(_routeStartTime!)
        : Duration.zero;
    
    logD('🏁 Route progress tracking stopped | '
         'Duration: ${duration.inMinutes}m ${duration.inSeconds % 60}s | '
         'Distance: ${(_totalDistanceTraveled / 1000).toStringAsFixed(2)}km');
  }
  
  /// Update vehicle position and get detailed progress information
  RouteProgressUpdate updatePosition(Location vehicleLocation) {
    final instructionResult = _instructionManager.updateVehiclePosition(vehicleLocation);
    
    // Calculate movement since last update
    final movement = _calculateMovementDistance(vehicleLocation);
    if (movement >= _minMovementThreshold) {
      _totalDistanceTraveled += movement;
    }
    
    // Update progress state
    final newState = RouteProgressState(
      vehicleLocation: vehicleLocation,
      routeProgress: instructionResult.progress,
      currentInstruction: instructionResult.instruction,
      isOffRoute: instructionResult.isOffRoute,
      distanceFromRoute: instructionResult.distanceFromRoute,
      averageSpeed: _calculateAverageSpeed(),
      estimatedTimeRemaining: _calculateETA(instructionResult.progress),
      routeCompletionPercentage: (instructionResult.progress?.routeProgress ?? 0.0) * 100,
    );
    
    _currentState = newState;
    
    // Add to history for analytics
    _addProgressSnapshot(newState);
    
    return RouteProgressUpdate(
      state: newState,
      hasSignificantChange: _hasSignificantChange(instructionResult),
      analytics: _generateAnalytics(),
    );
  }
  
  /// Calculate movement distance since last position
  double _calculateMovementDistance(Location currentLocation) {
    final previousLocation = _currentState.vehicleLocation;
    if (previousLocation == null) return 0.0;
    
    return Geolocator.distanceBetween(
      previousLocation.latitude,
      previousLocation.longitude,
      currentLocation.latitude,
      currentLocation.longitude,
    );
  }
  
  /// Calculate average speed over the route
  double _calculateAverageSpeed() {
    if (_routeStartTime == null || _totalDistanceTraveled == 0) return 0.0;
    
    final elapsedTime = DateTime.now().difference(_routeStartTime!);
    final elapsedHours = elapsedTime.inMilliseconds / (1000 * 60 * 60);
    
    if (elapsedHours == 0) return 0.0;
    
    return (_totalDistanceTraveled / 1000) / elapsedHours; // km/h
  }
  
  /// Calculate estimated time of arrival
  Duration? _calculateETA(RouteProgress? progress) {
    if (progress == null || progress.totalRouteDistance == 0) return null;
    
    final remainingDistance = progress.totalRouteDistance * (1.0 - progress.routeProgress);
    final averageSpeed = _calculateAverageSpeed();
    
    if (averageSpeed <= 0) {
      // Use default city speed
      const defaultSpeedKmh = 30.0;
      final etaHours = (remainingDistance / 1000) / defaultSpeedKmh;
      return Duration(milliseconds: (etaHours * 60 * 60 * 1000).round());
    }
    
    final etaHours = (remainingDistance / 1000) / averageSpeed;
    return Duration(milliseconds: (etaHours * 60 * 60 * 1000).round());
  }
  
  /// Check if there's a significant change requiring UI update
  bool _hasSignificantChange(NavigationInstructionResult result) {
    final previousInstruction = _currentState.currentInstruction;
    final currentInstruction = result.instruction;
    
    // Instruction changed
    if (previousInstruction?.instruction != currentInstruction?.instruction) {
      return true;
    }
    
    // Off-route status changed
    if (_currentState.isOffRoute != result.isOffRoute) {
      return true;
    }
    
    // Significant progress change (>2%)
    final previousProgress = _currentState.routeCompletionPercentage;
    final currentProgress = (result.progress?.routeProgress ?? 0.0) * 100;
    if ((currentProgress - previousProgress).abs() > 2.0) {
      return true;
    }
    
    return false;
  }
  
  /// Add progress snapshot to history
  void _addProgressSnapshot(RouteProgressState state) {
    final snapshot = RouteProgressSnapshot(
      timestamp: DateTime.now(),
      state: state,
    );
    
    _progressHistory.add(snapshot);
    
    // Keep history size manageable
    if (_progressHistory.length > _maxHistoryLength) {
      _progressHistory.removeAt(0);
    }
  }
  
  /// Update progress analytics periodically
  void _updateProgressAnalytics() {
    if (_progressHistory.isEmpty) return;
    
    final analytics = _generateAnalytics();
    
    // Only log if there's meaningful progress or speed
    if (analytics.completionPercentage > 0.1 || analytics.averageSpeedKmh > 0.1) {
      logD('📊 Route Analytics | '
           'Progress: ${analytics.completionPercentage.toStringAsFixed(1)}% | '
           'Avg Speed: ${analytics.averageSpeedKmh.toStringAsFixed(1)} km/h | '
           'ETA: ${analytics.estimatedTimeRemaining?.inMinutes ?? 0}m');
    }
  }
  
  /// Generate route analytics
  RouteAnalytics _generateAnalytics() {
    final progress = _currentState.routeProgress;
    
    return RouteAnalytics(
      completionPercentage: _currentState.routeCompletionPercentage,
      averageSpeedKmh: _calculateAverageSpeed(),
      totalDistanceTraveledKm: _totalDistanceTraveled / 1000,
      estimatedTimeRemaining: _calculateETA(progress),
      timeElapsed: _routeStartTime != null 
          ? DateTime.now().difference(_routeStartTime!)
          : Duration.zero,
      isOnTrack: !_currentState.isOffRoute,
      instructionChanges: _countInstructionChanges(),
      offRouteEvents: _countOffRouteEvents(),
    );
  }
  
  /// Count instruction changes from history
  int _countInstructionChanges() {
    if (_progressHistory.length < 2) return 0;
    
    int changes = 0;
    for (int i = 1; i < _progressHistory.length; i++) {
      final prev = _progressHistory[i - 1].state.currentInstruction?.instruction;
      final curr = _progressHistory[i].state.currentInstruction?.instruction;
      if (prev != curr) changes++;
    }
    return changes;
  }
  
  /// Count off-route events from history
  int _countOffRouteEvents() {
    if (_progressHistory.length < 2) return 0;
    
    int events = 0;
    for (int i = 1; i < _progressHistory.length; i++) {
      final prevOffRoute = _progressHistory[i - 1].state.isOffRoute;
      final currOffRoute = _progressHistory[i].state.isOffRoute;
      if (!prevOffRoute && currOffRoute) events++; // Went off-route
    }
    return events;
  }
  
  /// Get current progress state
  RouteProgressState get currentState => _currentState;
  
  /// Get progress history for analysis
  List<RouteProgressSnapshot> get progressHistory => List.unmodifiable(_progressHistory);
  
  /// Check if tracking is active
  bool get isTracking => _progressUpdateTimer?.isActive == true;
  
  /// Dispose resources
  void dispose() {
    stopTracking();
    _progressHistory.clear();
  }
}

/// Complete route progress state
class RouteProgressState {
  final Location? vehicleLocation;
  final RouteProgress? routeProgress;
  final NavigationInstruction? currentInstruction;
  final bool isOffRoute;
  final double distanceFromRoute;
  final double averageSpeed; // km/h
  final Duration? estimatedTimeRemaining;
  final double routeCompletionPercentage;
  
  const RouteProgressState({
    required this.vehicleLocation,
    required this.routeProgress,
    required this.currentInstruction,
    required this.isOffRoute,
    required this.distanceFromRoute,
    required this.averageSpeed,
    required this.estimatedTimeRemaining,
    required this.routeCompletionPercentage,
  });
  
  factory RouteProgressState.initial() {
    return const RouteProgressState(
      vehicleLocation: null,
      routeProgress: null,
      currentInstruction: null,
      isOffRoute: false,
      distanceFromRoute: 0.0,
      averageSpeed: 0.0,
      estimatedTimeRemaining: null,
      routeCompletionPercentage: 0.0,
    );
  }
}

/// Route progress update result
class RouteProgressUpdate {
  final RouteProgressState state;
  final bool hasSignificantChange;
  final RouteAnalytics analytics;
  
  const RouteProgressUpdate({
    required this.state,
    required this.hasSignificantChange,
    required this.analytics,
  });
}

/// Progress snapshot for history tracking
class RouteProgressSnapshot {
  final DateTime timestamp;
  final RouteProgressState state;
  
  const RouteProgressSnapshot({
    required this.timestamp,
    required this.state,
  });
}

/// Route analytics data
class RouteAnalytics {
  final double completionPercentage;
  final double averageSpeedKmh;
  final double totalDistanceTraveledKm;
  final Duration? estimatedTimeRemaining;
  final Duration timeElapsed;
  final bool isOnTrack;
  final int instructionChanges;
  final int offRouteEvents;
  
  const RouteAnalytics({
    required this.completionPercentage,
    required this.averageSpeedKmh,
    required this.totalDistanceTraveledKm,
    required this.estimatedTimeRemaining,
    required this.timeElapsed,
    required this.isOnTrack,
    required this.instructionChanges,
    required this.offRouteEvents,
  });
}