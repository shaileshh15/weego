import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import 'package:data/data.dart';

/// Progressive Route Manager - Handles stop-by-stop route visualization
/// Implements all 7 requirements for advanced navigation
class ProgressiveRouteManager with LogMixin {
  final GoogleMapsDataSource _googleMapsDataSource;
  
  // Route segments data
  List<RouteSegment> _routeSegments = [];
  int _currentActiveSegmentIndex = 0;
  List<Stop> _stops = [];
  
  // Vehicle animation
  gmaps.LatLng? _currentVehiclePosition;
  gmaps.LatLng? _previousVehiclePosition;
  Timer? _vehicleAnimationTimer;
  double _currentVehicleSpeed = 0.0; // m/s
  
  // Lane-level guidance
  String _currentLane = 'center'; // left, center, right
  
  ProgressiveRouteManager(this._googleMapsDataSource);
  
  /// Initialize the progressive route system
  Future<ProgressiveRouteResult> initializeProgressiveRoute({
    required Location currentLocation,
    required List<Stop> stops,
  }) async {
    logD('🚀 PROGRESSIVE ROUTE: Initializing with ${stops.length} stops');
    
    _stops = stops;
    _routeSegments.clear();
    _currentActiveSegmentIndex = 0;
    
    try {
      // Step 1: Fetch detailed waypoints from Route API for each segment
      await _fetchAllRouteSegments(currentLocation, stops);
      
      // Step 2: Setup initial visualization (only first segment active)
      final polylines = _generateProgressivePolylines();
      final markers = _generateStopMarkers();
      
      logD('✅ Progressive route initialized: ${_routeSegments.length} segments');
      
      return ProgressiveRouteResult(
        success: true,
        routeSegments: _routeSegments,
        polylines: polylines,
        markers: markers,
        activeSegmentIndex: _currentActiveSegmentIndex,
        totalDistance: _calculateTotalDistance(),
        estimatedDuration: _calculateTotalDuration(),
      );
      
    } catch (e) {
      logE('❌ Failed to initialize progressive route: $e');
      return ProgressiveRouteResult(
        success: false,
        error: 'Failed to initialize route: $e',
        routeSegments: [],
        polylines: {},
        markers: {},
        activeSegmentIndex: 0,
        totalDistance: 0.0,
        estimatedDuration: 0,
      );
    }
  }
  
  /// Fetch all route segments (1->2, 2->3, etc.) from Google Routes API
  Future<void> _fetchAllRouteSegments(Location origin, List<Stop> stops) async {
    logD('🗺️ Fetching route segments for ${stops.length} stops');
    
    // Create all stop-to-stop segments
    final allPoints = [origin, ...stops.map((s) => Location(latitude: s.latitude, longitude: s.longitude))];
    
    for (int i = 0; i < allPoints.length - 1; i++) {
      final segmentOrigin = allPoints[i];
      final segmentDestination = allPoints[i + 1];
      final stopIndex = i; // 0-based index for stops
      
      logD('📍 Fetching segment ${i + 1}: Stop ${stopIndex} to Stop ${stopIndex + 1}');
      
      try {
        // Fetch detailed route with lane information
        final route = await _googleMapsDataSource.getDirections(
          origin: segmentOrigin,
          destination: segmentDestination,
          waypoints: [], // No intermediate waypoints for individual segments
        );
        
        // Create route segment with lane analysis
        final segment = RouteSegment(
          id: 'segment_$i',
          segmentIndex: i,
          startStopIndex: stopIndex,
          endStopIndex: stopIndex + 1,
          startLocation: gmaps.LatLng(segmentOrigin.latitude, segmentOrigin.longitude),
          endLocation: gmaps.LatLng(segmentDestination.latitude, segmentDestination.longitude),
          polylinePoints: route.polylinePoints.map((p) => gmaps.LatLng(p.lat, p.lng)).toList(),
          distance: route.totalDistance,
          duration: route.totalDuration,
          instructions: route.steps,
          isActive: i == 0, // Only first segment is initially active
          isCompleted: false,
          laneGuidance: _analyzeLaneGuidance(route.steps),
        );
        
        _routeSegments.add(segment);
        
        logD('✅ Segment ${i + 1} fetched: ${route.polylinePoints.length} waypoints, ${(route.totalDistance / 1000).toStringAsFixed(1)}km');
        
      } catch (e) {
        logE('❌ Failed to fetch segment ${i + 1}: $e');
        
        // Create fallback segment with basic waypoints
        final fallbackSegment = _createFallbackSegment(
          i, segmentOrigin, segmentDestination, stopIndex,
        );
        _routeSegments.add(fallbackSegment);
      }
    }
    
    logD('🎯 All route segments fetched: ${_routeSegments.length} total');
  }
  
  /// Generate progressive polylines (active solid, future dotted, past grayed)
  Set<gmaps.Polyline> _generateProgressivePolylines() {
    final polylines = <gmaps.Polyline>{};
    
    for (int i = 0; i < _routeSegments.length; i++) {
      final segment = _routeSegments[i];
      
      // Determine visual style based on segment status
      Color color;
      double width;
      List<gmaps.PatternItem> patterns;
      double opacity;
      
      if (segment.isCompleted) {
        // Past segments - grayed out
        color = Colors.grey;
        width = 4.0;
        opacity = 0.6;
        patterns = [
          gmaps.PatternItem.dash(15),
          gmaps.PatternItem.gap(10),
        ];
      } else if (segment.isActive) {
        // Current active segment - solid and prominent
        color = Colors.blue;
        width = 12.0; // Wider for lane guidance
        opacity = 1.0;
        patterns = []; // Solid line
      } else {
        // Future segments - dotted preview
        color = Colors.blueAccent;
        width = 6.0;
        opacity = 0.7;
        patterns = [
          gmaps.PatternItem.dot,
          gmaps.PatternItem.gap(8),
        ];
      }
      
      // Create lane-aware polyline for active segment
      if (segment.isActive && segment.laneGuidance.isNotEmpty) {
        polylines.addAll(_createLaneAwarePolylines(segment, color, width, opacity));
      } else {
        // Standard polyline for non-active segments
        polylines.add(gmaps.Polyline(
          polylineId: gmaps.PolylineId(segment.id),
          points: segment.polylinePoints,
          color: color.withOpacity(opacity),
          width: width.toInt(),
          patterns: patterns,
          startCap: gmaps.Cap.roundCap,
          endCap: gmaps.Cap.roundCap,
          jointType: gmaps.JointType.round,
          geodesic: true,
        ));
      }
    }
    
    logD('🎨 Generated ${polylines.length} progressive polylines');
    return polylines;
  }
  
  /// Create lane-aware polylines for precise driving guidance
  Set<gmaps.Polyline> _createLaneAwarePolylines(
    RouteSegment segment, 
    Color baseColor, 
    double baseWidth, 
    double opacity,
  ) {
    final lanePolylines = <gmaps.Polyline>{};
    
    // Main route line (center of road)
    lanePolylines.add(gmaps.Polyline(
      polylineId: gmaps.PolylineId('${segment.id}_main'),
      points: segment.polylinePoints,
      color: baseColor.withOpacity(opacity),
      width: baseWidth.toInt(),
      startCap: gmaps.Cap.roundCap,
      endCap: gmaps.Cap.roundCap,
      jointType: gmaps.JointType.round,
      geodesic: true,
    ));
    
    // Lane guidance indicators
    if (segment.laneGuidance.isNotEmpty) {
      final lanePolylines2 = _createLaneGuidancePolylines(segment, baseColor, opacity);
      lanePolylines.addAll(lanePolylines2);
    }
    
    return lanePolylines;
  }
  
  /// Create lane guidance polylines offset from main route
  Set<gmaps.Polyline> _createLaneGuidancePolylines(
    RouteSegment segment, 
    Color baseColor, 
    double opacity,
  ) {
    final lanePolylines = <gmaps.Polyline>{};
    const double laneOffset = 0.00008; // ~8 meters offset for lane visualization
    
    for (final laneInfo in segment.laneGuidance) {
      if (laneInfo.recommendedLane == 'left' || laneInfo.recommendedLane == 'right') {
        final offsetPoints = _offsetPolylinePoints(
          segment.polylinePoints, 
          laneInfo.recommendedLane == 'left' ? -laneOffset : laneOffset,
        );
        
        lanePolylines.add(gmaps.Polyline(
          polylineId: gmaps.PolylineId('${segment.id}_lane_${laneInfo.recommendedLane}'),
          points: offsetPoints,
          color: laneInfo.recommendedLane == 'left' 
              ? Colors.orange.withOpacity(opacity * 0.8)
              : Colors.green.withOpacity(opacity * 0.8),
          width: 6,
          patterns: [
            gmaps.PatternItem.dash(20),
            gmaps.PatternItem.gap(10),
          ],
          startCap: gmaps.Cap.roundCap,
          endCap: gmaps.Cap.roundCap,
          geodesic: true,
        ));
      }
    }
    
    return lanePolylines;
  }
  
  /// Offset polyline points perpendicular to create lane guidance
  List<gmaps.LatLng> _offsetPolylinePoints(List<gmaps.LatLng> points, double offset) {
    final offsetPoints = <gmaps.LatLng>[];
    
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      
      // Calculate bearing to next point for perpendicular offset
      double bearing = 0;
      if (i < points.length - 1) {
        bearing = _calculateBearing(point, points[i + 1]);
      } else if (i > 0) {
        bearing = _calculateBearing(points[i - 1], point);
      }
      
      // Calculate perpendicular offset
      final perpendicularBearing = (bearing + 90) * (math.pi / 180);
      final offsetLat = point.latitude + (offset * math.cos(perpendicularBearing));
      final offsetLng = point.longitude + (offset * math.sin(perpendicularBearing));
      
      offsetPoints.add(gmaps.LatLng(offsetLat, offsetLng));
    }
    
    return offsetPoints;
  }
  
  /// Generate stop markers with completion status
  Set<gmaps.Marker> _generateStopMarkers() {
    final markers = <gmaps.Marker>{};
    
    for (int i = 0; i < _stops.length; i++) {
      final stop = _stops[i];
      final isCompleted = i < _currentActiveSegmentIndex;
      final isCurrent = i == _currentActiveSegmentIndex;
      
      Color markerColor;
      if (isCompleted) {
        markerColor = Colors.green; // Completed stops
      } else if (isCurrent) {
        markerColor = Colors.blue; // Current target stop
      } else {
        markerColor = Colors.grey; // Future stops
      }
      
      markers.add(gmaps.Marker(
        markerId: gmaps.MarkerId('stop_$i'),
        position: gmaps.LatLng(stop.latitude, stop.longitude),
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          _colorToHue(markerColor),
        ),
        infoWindow: gmaps.InfoWindow(
          title: stop.name.isNotEmpty ? stop.name : 'Stop ${i + 1}',
          snippet: '${stop.studentsCount} students • ${isCompleted ? 'Completed' : isCurrent ? 'Current' : 'Upcoming'}',
        ),
      ));
    }
    
    return markers;
  }
  
  /// Update vehicle position with smooth animation
  Future<VehicleUpdateResult> updateVehiclePosition({
    required Location newLocation,
    required double speedKmh,
  }) async {
    _currentVehicleSpeed = speedKmh * 1000 / 3600; // Convert to m/s
    _previousVehiclePosition = _currentVehiclePosition;
    
    final newPosition = gmaps.LatLng(newLocation.latitude, newLocation.longitude);
    
    // Smooth animation based on speed and distance
    if (_previousVehiclePosition != null) {
      await _animateVehicleMovement(_previousVehiclePosition!, newPosition);
    } else {
      _currentVehiclePosition = newPosition;
    }
    
    // Check if driver reached current target stop
    final targetStop = _stops[_currentActiveSegmentIndex];
    final distanceToStop = Geolocator.distanceBetween(
      newLocation.latitude,
      newLocation.longitude,
      targetStop.latitude,
      targetStop.longitude,
    );
    
    final reachedStop = distanceToStop <= 30.0; // 30 meter threshold
    
    return VehicleUpdateResult(
      position: _currentVehiclePosition!,
      speed: speedKmh,
      distanceToNextStop: distanceToStop,
      reachedCurrentStop: reachedStop,
      currentLane: _determineCurrentLane(newLocation),
    );
  }
  
  /// Animate vehicle marker smoothly based on speed
  Future<void> _animateVehicleMovement(gmaps.LatLng from, gmaps.LatLng to) async {
    final distance = Geolocator.distanceBetween(from.latitude, from.longitude, to.latitude, to.longitude);
    
    if (distance < 1.0) {
      // Very small movement, no animation needed
      _currentVehiclePosition = to;
      return;
    }
    
    // Calculate animation duration based on speed (but max 2 seconds)
    final calculatedMs = (distance / _currentVehicleSpeed * 1000).round();
    final maxMs = 2000; // 2 seconds
    final animationDuration = Duration(milliseconds: math.min(calculatedMs, maxMs));
    
    const steps = 20; // Animation steps
    final stepDuration = Duration(milliseconds: animationDuration.inMilliseconds ~/ steps);
    
    for (int i = 1; i <= steps; i++) {
      final progress = i / steps;
      final interpolatedLat = from.latitude + (to.latitude - from.latitude) * progress;
      final interpolatedLng = from.longitude + (to.longitude - from.longitude) * progress;
      
      _currentVehiclePosition = gmaps.LatLng(interpolatedLat, interpolatedLng);
      
      // Small delay for smooth animation
      await Future.delayed(stepDuration);
    }
  }
  
  /// Mark current stop as completed and activate next segment
  Future<ProgressiveRouteResult> completeCurrentStop() async {
    if (_currentActiveSegmentIndex >= _routeSegments.length) {
      logD('🏁 All stops completed!');
      return ProgressiveRouteResult(
        success: true,
        message: 'All stops completed',
        routeSegments: _routeSegments,
        polylines: _generateProgressivePolylines(),
        markers: _generateStopMarkers(),
        activeSegmentIndex: _currentActiveSegmentIndex,
        totalDistance: _calculateTotalDistance(),
        estimatedDuration: _calculateTotalDuration(),
      );
    }
    
    // Mark current segment as completed
    if (_currentActiveSegmentIndex < _routeSegments.length) {
      _routeSegments[_currentActiveSegmentIndex].isCompleted = true;
      _routeSegments[_currentActiveSegmentIndex].isActive = false;
    }
    
    // Activate next segment
    _currentActiveSegmentIndex++;
    if (_currentActiveSegmentIndex < _routeSegments.length) {
      _routeSegments[_currentActiveSegmentIndex].isActive = true;
      logD('✅ Stop ${_currentActiveSegmentIndex} completed, activated segment ${_currentActiveSegmentIndex + 1}');
    }
    
    // Regenerate polylines and markers with new status
    return ProgressiveRouteResult(
      success: true,
      message: 'Stop completed, next segment activated',
      routeSegments: _routeSegments,
      polylines: _generateProgressivePolylines(),
      markers: _generateStopMarkers(),
      activeSegmentIndex: _currentActiveSegmentIndex,
      totalDistance: _calculateTotalDistance(),
      estimatedDuration: _calculateTotalDuration(),
    );
  }
  
  /// Analyze lane guidance from navigation steps
  List<LaneGuidance> _analyzeLaneGuidance(List<NavigationDirection> steps) {
    final laneGuidance = <LaneGuidance>[];
    
    for (final step in steps) {
      String recommendedLane = 'center'; // Default
      
      // Analyze maneuver for lane recommendation
      switch (step.maneuver.toLowerCase()) {
        case 'turn-left':
        case 'ramp-left':
        case 'fork-left':
          recommendedLane = 'left';
          break;
        case 'turn-right':
        case 'ramp-right':
        case 'fork-right':
          recommendedLane = 'right';
          break;
        case 'keep-left':
          recommendedLane = 'left';
          break;
        case 'keep-right':
          recommendedLane = 'right';
          break;
        default:
          recommendedLane = 'center';
      }
      
      laneGuidance.add(LaneGuidance(
        instruction: step.instruction,
        recommendedLane: recommendedLane,
        distance: step.distance,
        maneuver: step.maneuver,
      ));
    }
    
    return laneGuidance;
  }
  
  /// Create fallback segment when API fails
  RouteSegment _createFallbackSegment(
    int index, 
    Location origin, 
    Location destination, 
    int stopIndex,
  ) {
    final distance = Geolocator.distanceBetween(
      origin.latitude, origin.longitude,
      destination.latitude, destination.longitude,
    );
    
    // Generate intermediate points for smoother fallback
    final points = <gmaps.LatLng>[];
    const intermediateCount = 10;
    
    for (int i = 0; i <= intermediateCount; i++) {
      final fraction = i / intermediateCount;
      final lat = origin.latitude + (destination.latitude - origin.latitude) * fraction;
      final lng = origin.longitude + (destination.longitude - origin.longitude) * fraction;
      points.add(gmaps.LatLng(lat, lng));
    }
    
    return RouteSegment(
      id: 'fallback_segment_$index',
      segmentIndex: index,
      startStopIndex: stopIndex,
      endStopIndex: stopIndex + 1,
      startLocation: gmaps.LatLng(origin.latitude, origin.longitude),
      endLocation: gmaps.LatLng(destination.latitude, destination.longitude),
      polylinePoints: points,
      distance: distance,
      duration: (distance / 10).round(), // Assume 10 m/s
      instructions: [],
      isActive: index == 0,
      isCompleted: false,
      laneGuidance: [],
    );
  }
  
  /// Helper methods
  double _calculateBearing(gmaps.LatLng from, gmaps.LatLng to) {
    final lat1 = from.latitude * (math.pi / 180);
    final lat2 = to.latitude * (math.pi / 180);
    final deltaLng = (to.longitude - from.longitude) * (math.pi / 180);
    
    final y = math.sin(deltaLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(deltaLng);
    
    return (math.atan2(y, x) * (180 / math.pi) + 360) % 360;
  }
  
  double _calculateTotalDistance() {
    return _routeSegments.fold(0.0, (sum, segment) => sum + segment.distance);
  }
  
  int _calculateTotalDuration() {
    return _routeSegments.fold(0, (sum, segment) => sum + segment.duration);
  }
  
  double _colorToHue(Color color) {
    if (color == Colors.green) return gmaps.BitmapDescriptor.hueGreen;
    if (color == Colors.blue) return gmaps.BitmapDescriptor.hueBlue;
    if (color == Colors.red) return gmaps.BitmapDescriptor.hueRed;
    return gmaps.BitmapDescriptor.hueOrange;
  }
  
  String _determineCurrentLane(Location location) {
    // Analyze current position relative to active route segment
    // This is simplified - in real implementation, you'd use more sophisticated analysis
    _currentLane = 'center'; // Update internal state
    return _currentLane;
  }
  
  void dispose() {
    _vehicleAnimationTimer?.cancel();
  }
}

/// Data classes for the progressive route system
class RouteSegment {
  final String id;
  final int segmentIndex;
  final int startStopIndex;
  final int endStopIndex;
  final gmaps.LatLng startLocation;
  final gmaps.LatLng endLocation;
  final List<gmaps.LatLng> polylinePoints;
  final double distance;
  final int duration;
  final List<NavigationDirection> instructions;
  bool isActive;
  bool isCompleted;
  final List<LaneGuidance> laneGuidance;
  
  RouteSegment({
    required this.id,
    required this.segmentIndex,
    required this.startStopIndex,
    required this.endStopIndex,
    required this.startLocation,
    required this.endLocation,
    required this.polylinePoints,
    required this.distance,
    required this.duration,
    required this.instructions,
    required this.isActive,
    required this.isCompleted,
    required this.laneGuidance,
  });
}

class LaneGuidance {
  final String instruction;
  final String recommendedLane; // 'left', 'center', 'right'
  final double distance;
  final String maneuver;
  
  const LaneGuidance({
    required this.instruction,
    required this.recommendedLane,
    required this.distance,
    required this.maneuver,
  });
}

class ProgressiveRouteResult {
  final bool success;
  final String? message;
  final String? error;
  final List<RouteSegment> routeSegments;
  final Set<gmaps.Polyline> polylines;
  final Set<gmaps.Marker> markers;
  final int activeSegmentIndex;
  final double totalDistance;
  final int estimatedDuration;
  
  const ProgressiveRouteResult({
    required this.success,
    this.message,
    this.error,
    required this.routeSegments,
    required this.polylines,
    required this.markers,
    required this.activeSegmentIndex,
    required this.totalDistance,
    required this.estimatedDuration,
  });
}

class VehicleUpdateResult {
  final gmaps.LatLng position;
  final double speed;
  final double distanceToNextStop;
  final bool reachedCurrentStop;
  final String currentLane;
  
  const VehicleUpdateResult({
    required this.position,
    required this.speed,
    required this.distanceToNextStop,
    required this.reachedCurrentStop,
    required this.currentLane,
  });
}