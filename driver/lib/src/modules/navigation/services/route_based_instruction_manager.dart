import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import '../model/navigation_instruction.dart';

/// Route-based instruction manager that uses actual route geometry
/// instead of manual distance calculations for accurate navigation guidance
class RouteBasedInstructionManager with LogMixin {
  final List<gmaps.LatLng> _routePolyline = [];
  final List<NavigationInstruction> _instructions = [];
  RouteProgress? _currentProgress;
  
  // Route snapping configuration
  static const double _snapThreshold = 50.0; // 50m max distance to snap to route
  static const double _instructionAdvanceDistance = 200.0; // Show instruction 200m ahead
  static const double _instructionSwitchDistance = 50.0; // Switch instruction 50m before
  
  /// Initialize the manager with route data from Google Routes API
  void initializeRoute({
    required List<gmaps.LatLng> routePolyline,
    required List<NavigationInstruction> instructions,
  }) {
    _routePolyline.clear();
    _routePolyline.addAll(routePolyline);
    
    _instructions.clear();
    _instructions.addAll(instructions);
    
    // Initialize route progress
    _currentProgress = RouteProgress(
      routeProgress: 0.0,
      currentInstructionIndex: 0,
      distanceToNextInstruction: _instructions.isNotEmpty ? _instructions.first.distanceInMeters : 0.0,
      vehiclePositionOnRoute: _routePolyline.isNotEmpty ? _routePolyline.first : null,
      totalRouteDistance: _calculateTotalRouteDistance(),
    );
    
    logD('🗺️ Route initialized: ${_routePolyline.length} polyline points, ${_instructions.length} instructions');
    
    // Debug instruction positions
    for (int i = 0; i < math.min(5, _instructions.length); i++) {
      final instruction = _instructions[i];
      logD('📍 Instruction $i: "${instruction.instruction}" at ${instruction.distanceInMeters.round()}m');
    }
    
    logD('🎯 Total route distance: ${_calculateTotalRouteDistance().round()}m');
  }
  
  /// Update vehicle position and get current navigation instruction
  NavigationInstructionResult updateVehiclePosition(Location vehicleLocation) {
    if (_routePolyline.isEmpty || _instructions.isEmpty) {
      return NavigationInstructionResult(
        instruction: null,
        progress: null,
        isOffRoute: false,
        distanceFromRoute: 0.0,
      );
    }
    
    final vehiclePosition = gmaps.LatLng(vehicleLocation.latitude, vehicleLocation.longitude);
    
    // 1. Snap vehicle to route polyline
    final snapResult = _snapToRoute(vehiclePosition);
    
    // 2. Calculate route progress
    final progress = _calculateRouteProgress(snapResult);
    
    // 3. Determine current instruction based on route progress
    final currentInstruction = _getCurrentInstructionByProgress(progress);
    
    // 4. Check if vehicle is off-route
    final isOffRoute = snapResult.distanceFromRoute > _snapThreshold;
    
    _currentProgress = progress;
    
    logD('🧭 Vehicle Update: Pos(${vehiclePosition.latitude.toStringAsFixed(6)}, '
         '${vehiclePosition.longitude.toStringAsFixed(6)}) | '
         'Snapped: ${snapResult.distanceFromRoute.round()}m away | '
         'Route Progress: ${(progress.routeProgress * 100).toStringAsFixed(1)}%');
    logD('📍 Instruction: "${currentInstruction?.instruction ?? 'None'}" | '
         'Distance: ${progress.distanceToNextInstruction.round()}m | '
         'Index: ${progress.currentInstructionIndex}/${_instructions.length}');
    
    return NavigationInstructionResult(
      instruction: currentInstruction,
      progress: progress,
      isOffRoute: isOffRoute,
      distanceFromRoute: snapResult.distanceFromRoute,
    );
  }
  
  /// Snap vehicle position to the nearest point on route polyline
  RouteSnapResult _snapToRoute(gmaps.LatLng vehiclePosition) {
    if (_routePolyline.isEmpty) {
      return RouteSnapResult(
        snappedPosition: vehiclePosition,
        routeIndex: 0,
        distanceFromRoute: 0.0,
        progressAlongSegment: 0.0,
      );
    }
    
    double minDistance = double.infinity;
    gmaps.LatLng? closestPoint;
    int closestSegmentIndex = 0;
    double progressAlongSegment = 0.0;
    
    // Find closest point on any polyline segment
    for (int i = 0; i < _routePolyline.length - 1; i++) {
      final segmentStart = _routePolyline[i];
      final segmentEnd = _routePolyline[i + 1];
      
      final closestPointOnSegment = _getClosestPointOnSegment(
        vehiclePosition, 
        segmentStart, 
        segmentEnd,
      );
      
      final distance = Geolocator.distanceBetween(
        vehiclePosition.latitude,
        vehiclePosition.longitude,
        closestPointOnSegment.point.latitude,
        closestPointOnSegment.point.longitude,
      );
      
      if (distance < minDistance) {
        minDistance = distance;
        closestPoint = closestPointOnSegment.point;
        closestSegmentIndex = i;
        progressAlongSegment = closestPointOnSegment.progress;
      }
    }
    
    return RouteSnapResult(
      snappedPosition: closestPoint ?? vehiclePosition,
      routeIndex: closestSegmentIndex,
      distanceFromRoute: minDistance,
      progressAlongSegment: progressAlongSegment,
    );
  }
  
  /// Calculate route progress based on snapped position
  RouteProgress _calculateRouteProgress(RouteSnapResult snapResult) {
    if (_routePolyline.isEmpty) {
      return RouteProgress(
        routeProgress: 0.0,
        currentInstructionIndex: 0,
        distanceToNextInstruction: 0.0,
        vehiclePositionOnRoute: null,
        totalRouteDistance: 0.0,
      );
    }
    
    // Calculate distance traveled along route
    double distanceTraveled = 0.0;
    
    // Add complete segments before current segment
    for (int i = 0; i < snapResult.routeIndex; i++) {
      distanceTraveled += Geolocator.distanceBetween(
        _routePolyline[i].latitude,
        _routePolyline[i].longitude,
        _routePolyline[i + 1].latitude,
        _routePolyline[i + 1].longitude,
      );
    }
    
    // Add partial distance along current segment
    if (snapResult.routeIndex < _routePolyline.length - 1) {
      final segmentDistance = Geolocator.distanceBetween(
        _routePolyline[snapResult.routeIndex].latitude,
        _routePolyline[snapResult.routeIndex].longitude,
        _routePolyline[snapResult.routeIndex + 1].latitude,
        _routePolyline[snapResult.routeIndex + 1].longitude,
      );
      distanceTraveled += segmentDistance * snapResult.progressAlongSegment;
    }
    
    final totalDistance = _calculateTotalRouteDistance();
    final routeProgress = totalDistance > 0 ? distanceTraveled / totalDistance : 0.0;
    
    // Find current instruction index and distance to next instruction
    int currentInstructionIndex = 0;
    double distanceToNextInstruction = 0.0;
    
    // Find the next instruction that's ahead of the vehicle (with advance notice)
    for (int i = 0; i < _instructions.length; i++) {
      final instruction = _instructions[i];
      final instructionDistance = instruction.distanceInMeters;
      
      // Show instruction if we're within advance distance of it
      if (instructionDistance >= distanceTraveled - _instructionAdvanceDistance) {
        currentInstructionIndex = i;
        distanceToNextInstruction = math.max(0, instructionDistance - distanceTraveled);
        logD('🎯 Selected instruction $i at ${instructionDistance.round()}m (vehicle at ${distanceTraveled.round()}m)');
        break;
      }
    }
    
    // If no instruction found ahead, use the last one
    if (currentInstructionIndex == 0 && _instructions.isNotEmpty && distanceTraveled > _instructionAdvanceDistance) {
      currentInstructionIndex = _instructions.length - 1;
      distanceToNextInstruction = 0.0;
      logD('🏁 Using final instruction (route nearly complete)');
    }
    
    return RouteProgress(
      routeProgress: routeProgress.clamp(0.0, 1.0),
      currentInstructionIndex: currentInstructionIndex,
      distanceToNextInstruction: distanceToNextInstruction,
      vehiclePositionOnRoute: snapResult.snappedPosition,
      totalRouteDistance: totalDistance,
    );
  }
  
  /// Get current instruction based on route progress
  NavigationInstruction? _getCurrentInstructionByProgress(RouteProgress progress) {
    if (_instructions.isEmpty) return null;
    
    // Use route progress to determine instruction
    final instructionIndex = progress.currentInstructionIndex;
    
    if (instructionIndex >= 0 && instructionIndex < _instructions.length) {
      final instruction = _instructions[instructionIndex];
      
      // Check if we should advance to next instruction
      if (progress.distanceToNextInstruction <= _instructionSwitchDistance && 
          instructionIndex + 1 < _instructions.length) {
        return _instructions[instructionIndex + 1];
      }
      
      return instruction;
    }
    
    return _instructions.first;
  }
  
  /// Get closest point on a line segment
  PointOnSegment _getClosestPointOnSegment(
    gmaps.LatLng point,
    gmaps.LatLng segmentStart,
    gmaps.LatLng segmentEnd,
  ) {
    final dx = segmentEnd.longitude - segmentStart.longitude;
    final dy = segmentEnd.latitude - segmentStart.latitude;
    
    if (dx == 0 && dy == 0) {
      // Segment is just a point
      return PointOnSegment(point: segmentStart, progress: 0.0);
    }
    
    final t = ((point.longitude - segmentStart.longitude) * dx + 
               (point.latitude - segmentStart.latitude) * dy) / 
              (dx * dx + dy * dy);
    
    final clampedT = t.clamp(0.0, 1.0);
    
    final closestPoint = gmaps.LatLng(
      segmentStart.latitude + clampedT * dy,
      segmentStart.longitude + clampedT * dx,
    );
    
    return PointOnSegment(point: closestPoint, progress: clampedT);
  }
  
  /// Calculate total route distance
  double _calculateTotalRouteDistance() {
    if (_routePolyline.length < 2) return 0.0;
    
    double totalDistance = 0.0;
    for (int i = 0; i < _routePolyline.length - 1; i++) {
      totalDistance += Geolocator.distanceBetween(
        _routePolyline[i].latitude,
        _routePolyline[i].longitude,
        _routePolyline[i + 1].latitude,
        _routePolyline[i + 1].longitude,
      );
    }
    return totalDistance;
  }
  
  /// Get current route progress
  RouteProgress? get currentProgress => _currentProgress;
  
  /// Check if route is initialized
  bool get isInitialized => _routePolyline.isNotEmpty && _instructions.isNotEmpty;
  
  /// Dispose resources
  void dispose() {
    _routePolyline.clear();
    _instructions.clear();
    _currentProgress = null;
  }
}

/// Result of vehicle position update
class NavigationInstructionResult {
  final NavigationInstruction? instruction;
  final RouteProgress? progress;
  final bool isOffRoute;
  final double distanceFromRoute;
  
  const NavigationInstructionResult({
    required this.instruction,
    required this.progress,
    required this.isOffRoute,
    required this.distanceFromRoute,
  });
}

/// Route progress information
class RouteProgress {
  final double routeProgress; // 0.0 to 1.0
  final int currentInstructionIndex;
  final double distanceToNextInstruction; // meters along route
  final gmaps.LatLng? vehiclePositionOnRoute; // snapped position
  final double totalRouteDistance; // total route distance in meters
  
  const RouteProgress({
    required this.routeProgress,
    required this.currentInstructionIndex,
    required this.distanceToNextInstruction,
    required this.vehiclePositionOnRoute,
    required this.totalRouteDistance,
  });
}

/// Result of snapping vehicle to route
class RouteSnapResult {
  final gmaps.LatLng snappedPosition;
  final int routeIndex; // index of polyline segment
  final double distanceFromRoute; // meters from route
  final double progressAlongSegment; // 0.0 to 1.0 progress along segment
  
  const RouteSnapResult({
    required this.snappedPosition,
    required this.routeIndex,
    required this.distanceFromRoute,
    required this.progressAlongSegment,
  });
}

/// Point on a line segment
class PointOnSegment {
  final gmaps.LatLng point;
  final double progress; // 0.0 to 1.0
  
  const PointOnSegment({
    required this.point,
    required this.progress,
  });
}