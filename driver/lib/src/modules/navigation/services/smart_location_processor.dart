import 'package:domain/domain.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared/shared.dart';

class LocationUpdateDecision {
  final bool shouldUpdate;
  final String reason;
  final double? distanceMoved;
  final Duration? timeSinceLastUpdate;
  
  const LocationUpdateDecision({
    required this.shouldUpdate,
    required this.reason,
    this.distanceMoved,
    this.timeSinceLastUpdate,
  });
}

class SmartLocationProcessor with LogMixin {
  Location? _lastProcessedLocation;
  DateTime? _lastUpdateTime;
  double? _lastSpeed;
  int _consecutiveSkips = 0;
  
  // Adaptive thresholds based on movement
  static const double STATIONARY_DISTANCE_THRESHOLD = 3.0; // meters
  static const double SLOW_MOVEMENT_DISTANCE_THRESHOLD = 5.0; // meters  
  static const double NORMAL_MOVEMENT_DISTANCE_THRESHOLD = 10.0; // meters
  static const double FAST_MOVEMENT_DISTANCE_THRESHOLD = 20.0; // meters
  
  // Time-based thresholds
  static const Duration MIN_TIME_THRESHOLD_STATIONARY = Duration(seconds: 5);
  static const Duration MIN_TIME_THRESHOLD_MOVING = Duration(seconds: 2);
  static const Duration MAX_TIME_THRESHOLD = Duration(seconds: 15);
  
  // Speed thresholds (m/s)
  static const double STATIONARY_SPEED = 1.0; // ~3.6 km/h
  static const double SLOW_SPEED = 5.0; // ~18 km/h
  static const double NORMAL_SPEED = 15.0; // ~54 km/h
  
  static const int MAX_CONSECUTIVE_SKIPS = 5;
  
  LocationUpdateDecision shouldProcessLocation(Location newLocation) {
    final now = DateTime.now();
    final currentSpeed = double.tryParse(newLocation.speed) ?? 0.0;
    
    // Always process first location
    if (_lastProcessedLocation == null) {
      _updateLastProcessed(newLocation, now, currentSpeed);
      return LocationUpdateDecision(
        shouldUpdate: true,
        reason: 'First location update',
      );
    }
    
    final timeSinceLastUpdate = now.difference(_lastUpdateTime!);
    final distanceMoved = _calculateDistance(_lastProcessedLocation!, newLocation);
    
    // Force update if too much time has passed
    if (timeSinceLastUpdate > MAX_TIME_THRESHOLD) {
      _updateLastProcessed(newLocation, now, currentSpeed);
      return LocationUpdateDecision(
        shouldUpdate: true,
        reason: 'Maximum time threshold exceeded',
        distanceMoved: distanceMoved,
        timeSinceLastUpdate: timeSinceLastUpdate,
      );
    }
    
    // Force update if too many consecutive skips
    if (_consecutiveSkips >= MAX_CONSECUTIVE_SKIPS) {
      _updateLastProcessed(newLocation, now, currentSpeed);
      return LocationUpdateDecision(
        shouldUpdate: true,
        reason: 'Maximum consecutive skips exceeded',
        distanceMoved: distanceMoved,
        timeSinceLastUpdate: timeSinceLastUpdate,
      );
    }
    
    // Determine adaptive thresholds based on current speed
    final distanceThreshold = _getAdaptiveDistanceThreshold(currentSpeed);
    final timeThreshold = _getAdaptiveTimeThreshold(currentSpeed);
    
    // Check time threshold
    if (timeSinceLastUpdate < timeThreshold) {
      _consecutiveSkips++;
      return LocationUpdateDecision(
        shouldUpdate: false,
        reason: 'Time threshold not met (${timeSinceLastUpdate.inSeconds}s < ${timeThreshold.inSeconds}s)',
        distanceMoved: distanceMoved,
        timeSinceLastUpdate: timeSinceLastUpdate,
      );
    }
    
    // Check distance threshold
    if (distanceMoved < distanceThreshold) {
      _consecutiveSkips++;
      return LocationUpdateDecision(
        shouldUpdate: false,
        reason: 'Distance threshold not met (${distanceMoved.toStringAsFixed(1)}m < ${distanceThreshold}m)',
        distanceMoved: distanceMoved,
        timeSinceLastUpdate: timeSinceLastUpdate,
      );
    }
    
    // Check for significant speed change
    if (_lastSpeed != null && (currentSpeed - _lastSpeed!).abs() > 5.0) {
      _updateLastProcessed(newLocation, now, currentSpeed);
      return LocationUpdateDecision(
        shouldUpdate: true,
        reason: 'Significant speed change detected',
        distanceMoved: distanceMoved,
        timeSinceLastUpdate: timeSinceLastUpdate,
      );
    }
    
    // Location should be processed
    _updateLastProcessed(newLocation, now, currentSpeed);
    return LocationUpdateDecision(
      shouldUpdate: true,
      reason: 'Thresholds met (distance: ${distanceMoved.toStringAsFixed(1)}m, time: ${timeSinceLastUpdate.inSeconds}s)',
      distanceMoved: distanceMoved,
      timeSinceLastUpdate: timeSinceLastUpdate,
    );
  }
  
  void _updateLastProcessed(Location location, DateTime time, double speed) {
    _lastProcessedLocation = location;
    _lastUpdateTime = time;
    _lastSpeed = speed;
    _consecutiveSkips = 0;
  }
  
  double _getAdaptiveDistanceThreshold(double currentSpeed) {
    if (currentSpeed <= STATIONARY_SPEED) {
      return STATIONARY_DISTANCE_THRESHOLD;
    } else if (currentSpeed <= SLOW_SPEED) {
      return SLOW_MOVEMENT_DISTANCE_THRESHOLD;
    } else if (currentSpeed <= NORMAL_SPEED) {
      return NORMAL_MOVEMENT_DISTANCE_THRESHOLD;
    } else {
      return FAST_MOVEMENT_DISTANCE_THRESHOLD;
    }
  }
  
  Duration _getAdaptiveTimeThreshold(double currentSpeed) {
    return currentSpeed <= STATIONARY_SPEED 
        ? MIN_TIME_THRESHOLD_STATIONARY 
        : MIN_TIME_THRESHOLD_MOVING;
  }
  
  double _calculateDistance(Location from, Location to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }
  
  void reset() {
    _lastProcessedLocation = null;
    _lastUpdateTime = null;
    _lastSpeed = null;
    _consecutiveSkips = 0;
  }
  
  Map<String, dynamic> getProcessorStats() {
    return {
      'has_last_location': _lastProcessedLocation != null,
      'last_update_time': _lastUpdateTime?.toIso8601String(),
      'last_speed': _lastSpeed?.toStringAsFixed(2),
      'consecutive_skips': _consecutiveSkips,
      'time_since_last_update': _lastUpdateTime != null 
          ? DateTime.now().difference(_lastUpdateTime!).inSeconds 
          : null,
    };
  }
}