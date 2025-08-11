import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:data/data.dart';
import '../bloc/driver_navigation_bloc.dart';


class RouteRequest {
  final Location origin;
  final List<Stop> stops;
  final bool includeCompleted;
  final String tripId;
  
  const RouteRequest({
    required this.origin,
    required this.stops,
    required this.includeCompleted,
    required this.tripId,
  });
  
  String get cacheKey => 
      'route_${tripId}_${origin.latitude}_${origin.longitude}_${stops.length}_${includeCompleted}';
}

class RouteCalculationResult {
  final NavigationRoute route;
  final List<RouteSegmentData> segments;
  final bool isFromCache;
  final DateTime calculatedAt;
  
  const RouteCalculationResult({
    required this.route,
    required this.segments,
    required this.isFromCache,
    required this.calculatedAt,
  });
}

class RouteValidationResult {
  final bool isValid;
  final String? errorReason;
  final List<String> warnings;
  
  const RouteValidationResult({
    required this.isValid,
    this.errorReason,
    this.warnings = const [],
  });
  
  bool get hasWarnings => warnings.isNotEmpty;
}

class RouteCalculationService with LogMixin {
  final GoogleMapsDataSource _googleMapsDataSource;
  final Map<String, NavigationRoute> _routeCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  
  static const Duration CACHE_DURATION = Duration(minutes: 15);
  static const int MAX_CACHE_ENTRIES = 20;
  
  RouteCalculationService(this._googleMapsDataSource);
  
  Future<RouteCalculationResult> calculateOptimalRoute(RouteRequest request) async {
    logD('🛣️ Calculating optimal route for ${request.stops.length} stops');
    
    // Check cache first
    final cached = _getCachedRoute(request);
    if (cached != null) {
      logD('✨ Using cached route');
      final segments = await _calculateRouteSegments(cached, request);
      return RouteCalculationResult(
        route: cached,
        segments: segments,
        isFromCache: true,
        calculatedAt: _cacheTimestamps[request.cacheKey]!,
      );
    }
    
    // Calculate new route
    final route = await _calculateNewRoute(request);
    final segments = await _calculateRouteSegments(route, request);
    
    // Cache the result
    _cacheRoute(request.cacheKey, route);
    
    logD('✅ Route calculated with ${route.polylinePoints.length} points and ${segments.length} segments');
    
    return RouteCalculationResult(
      route: route,
      segments: segments,
      isFromCache: false,
      calculatedAt: DateTime.now(),
    );
  }
  
  Future<NavigationRoute> _calculateNewRoute(RouteRequest request) async {
    final stopsToInclude = request.includeCompleted 
        ? request.stops 
        : request.stops.where((stop) => !stop.completed).toList();
    
    if (stopsToInclude.isEmpty) {
      logD('⚠️ No stops to include in route calculation');
      return NavigationRoute(
        steps: [],
        polylinePoints: [],
        totalDistance: 0.0,
        totalDuration: 0,
        summary: 'No stops available',
      );
    }
    
    logD('📍 Including ${stopsToInclude.length} stops in route calculation');
    
    // Build waypoints for Google Maps API
    final waypoints = stopsToInclude.map((stop) => 
        Location(latitude: stop.latitude, longitude: stop.longitude)
    ).toList();
    
    try {
      final route = await _googleMapsDataSource.getDirections(
        origin: request.origin,
        destination: stopsToInclude.isNotEmpty 
          ? Location(
              latitude: stopsToInclude.last.latitude,
              longitude: stopsToInclude.last.longitude,
            )
          : request.origin,
        waypoints: waypoints.length > 1 ? waypoints.sublist(0, waypoints.length - 1) : [],
      );
      
      return route;
    } catch (e) {
      logE('❌ Failed to calculate route: $e');
      rethrow;
    }
  }
  
  Future<List<RouteSegmentData>> _calculateRouteSegments(
    NavigationRoute route, 
    RouteRequest request,
  ) async {
    final segments = <RouteSegmentData>[];
    final stops = request.stops;
    
    if (route.polylinePoints.isEmpty || stops.isEmpty) {
      logD('⚠️ No polyline points or stops available for segment calculation');
      return segments;
    }
    
    // Convert NavigationLocation to LatLng
    final polylinePoints = route.polylinePoints
        .map((point) => gmaps.LatLng(point.lat, point.lng))
        .toList();
    
    logD('🎨 Creating route segments from ${polylinePoints.length} polyline points');
    
    // Add completed stop segments (green dotted lines)
    _addCompletedStopSegments(segments, stops);
    
    // Add current navigation segment (blue solid line)
    _addCurrentNavigationSegment(segments, stops, polylinePoints, request.origin);
    
    logD('✅ Created ${segments.length} route segments');
    return segments;
  }
  
  void _addCompletedStopSegments(List<RouteSegmentData> segments, List<Stop> stops) {
    final completedStops = stops.where((stop) => stop.completed).toList();
    
    if (completedStops.length < 2) {
      logD('🟢 Less than 2 completed stops - no green segments needed');
      return;
    }
    
    logD('🟢 Creating ${completedStops.length - 1} green segments for completed stops');
    
    // Create segments between consecutive completed stops
    for (int i = 0; i < completedStops.length - 1; i++) {
      final fromStop = completedStops[i];
      final toStop = completedStops[i + 1];
      
      segments.add(RouteSegmentData(
        points: [
          gmaps.LatLng(fromStop.latitude, fromStop.longitude),
          gmaps.LatLng(toStop.latitude, toStop.longitude),
        ],
        color: Colors.green,
        opacity: 0.5,
        width: 6,
        patterns: [gmaps.PatternItem.dash(20), gmaps.PatternItem.dash(10)], // Dotted pattern
        type: 'completed_route',
        description: '${fromStop.name} → ${toStop.name} (Completed)',
      ));
    }
  }
  
  void _addCurrentNavigationSegment(
    List<RouteSegmentData> segments,
    List<Stop> stops,
    List<gmaps.LatLng> polylinePoints,
    Location currentLocation,
  ) {
    // Find first uncompleted stop
    final nextUncompletedStop = stops.firstWhere(
      (stop) => !stop.completed,
      orElse: () => stops.last,
    );
    
    logD('🔵 Creating blue segment to: ${nextUncompletedStop.name}');
    
    // Parse waypoint-based segments to get only the first segment
    final allSegments = _separateRouteByWaypoints(
      polylinePoints, 
      stops.where((s) => !s.completed).toList(), 
      currentLocation,
    );
    
    // Add only the first segment (current location → next uncompleted stop)
    if (allSegments.isNotEmpty) {
      segments.add(RouteSegmentData(
        points: allSegments.first,
        color: Colors.blue,
        opacity: 1.0,
        width: 8,
        patterns: [],
        type: 'active_route',
        description: 'Current location → ${nextUncompletedStop.name}',
      ));
      
      logD('🔵 Added blue segment with ${allSegments.first.length} points');
    }
  }
  
  List<List<gmaps.LatLng>> _separateRouteByWaypoints(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> uncompletedStops,
    Location currentLocation,
  ) {
    if (polylinePoints.isEmpty || uncompletedStops.isEmpty) {
      return [];
    }
    
    final segments = <List<gmaps.LatLng>>[];
    final currentLocationPoint = gmaps.LatLng(currentLocation.latitude, currentLocation.longitude);
    
    // Find current location on polyline
    int currentIndex = _findClosestPolylinePoint(polylinePoints, currentLocationPoint);
    
    // Create segment for each uncompleted stop
    for (int i = 0; i < uncompletedStops.length; i++) {
      final stop = uncompletedStops[i];
      final stopPoint = gmaps.LatLng(stop.latitude, stop.longitude);
      
      // Find stop position on polyline
      final stopIndex = _findClosestPolylinePoint(polylinePoints, stopPoint, currentIndex);
      
      // Create segment points
      final segmentPoints = <gmaps.LatLng>[];
      
      if (i == 0) {
        // First segment: current location → first uncompleted stop
        segmentPoints.add(currentLocationPoint);
      } else {
        // Subsequent segments: previous stop → current stop
        segmentPoints.add(gmaps.LatLng(uncompletedStops[i-1].latitude, uncompletedStops[i-1].longitude));
      }
      
      // Add intermediate polyline points
      if (currentIndex < stopIndex) {
        segmentPoints.addAll(polylinePoints.sublist(currentIndex + 1, stopIndex + 1));
      }
      segmentPoints.add(stopPoint);
      
      segments.add(segmentPoints);
      currentIndex = stopIndex;
    }
    
    return segments;
  }
  
  int _findClosestPolylinePoint(
    List<gmaps.LatLng> polylinePoints,
    gmaps.LatLng targetPoint, [
    int startIndex = 0,
  ]) {
    if (polylinePoints.isEmpty) return 0;
    
    double minDistance = double.infinity;
    int closestIndex = startIndex.clamp(0, polylinePoints.length - 1);
    
    for (int i = startIndex; i < polylinePoints.length; i++) {
      final distance = _calculateDistanceBetween(targetPoint, polylinePoints[i]);
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    
    return closestIndex;
  }
  
  double _calculateDistanceBetween(gmaps.LatLng point1, gmaps.LatLng point2) {
    // Simple Euclidean distance for close points
    final latDiff = point1.latitude - point2.latitude;
    final lngDiff = point1.longitude - point2.longitude;
    return (latDiff * latDiff + lngDiff * lngDiff);
  }
  
  RouteValidationResult validateRoute(NavigationRoute route, List<Stop> stops) {
    final warnings = <String>[];
    
    if (route.polylinePoints.isEmpty) {
      return RouteValidationResult(
        isValid: false,
        errorReason: 'Route has no polyline points',
      );
    }
    
    if (route.totalDistance <= 0) {
      warnings.add('Route has zero distance');
    }
    
    if (route.totalDuration <= 0) {
      warnings.add('Route has zero duration');
    }
    
    if (stops.isEmpty) {
      warnings.add('No stops provided for route validation');
    }
    
    return RouteValidationResult(
      isValid: true,
      warnings: warnings,
    );
  }
  
  NavigationRoute? _getCachedRoute(RouteRequest request) {
    final cacheKey = request.cacheKey;
    final cached = _routeCache[cacheKey];
    final timestamp = _cacheTimestamps[cacheKey];
    
    if (cached == null || timestamp == null) {
      return null;
    }
    
    // Check if cache is expired
    if (DateTime.now().difference(timestamp) > CACHE_DURATION) {
      _routeCache.remove(cacheKey);
      _cacheTimestamps.remove(cacheKey);
      return null;
    }
    
    return cached;
  }
  
  void _cacheRoute(String cacheKey, NavigationRoute route) {
    // Evict old entries if cache is full
    if (_routeCache.length >= MAX_CACHE_ENTRIES) {
      _evictOldestCacheEntry();
    }
    
    _routeCache[cacheKey] = route;
    _cacheTimestamps[cacheKey] = DateTime.now();
    
    logD('📦 Cached route with key: $cacheKey');
  }
  
  void _evictOldestCacheEntry() {
    if (_cacheTimestamps.isEmpty) return;
    
    // Find oldest entry
    final oldestEntry = _cacheTimestamps.entries
        .reduce((a, b) => a.value.isBefore(b.value) ? a : b);
    
    _routeCache.remove(oldestEntry.key);
    _cacheTimestamps.remove(oldestEntry.key);
    
    logD('🗑️ Evicted oldest cache entry: ${oldestEntry.key}');
  }
  
  void clearCache() {
    _routeCache.clear();
    _cacheTimestamps.clear();
    logD('🧹 Cleared route cache');
  }
  
  Map<String, dynamic> getCacheStats() {
    final now = DateTime.now();
    final validEntries = _cacheTimestamps.entries
        .where((entry) => now.difference(entry.value) <= CACHE_DURATION)
        .length;
    
    return {
      'total_entries': _routeCache.length,
      'valid_entries': validEntries,
      'cache_hit_potential': '${(validEntries / MAX_CACHE_ENTRIES * 100).toStringAsFixed(1)}%',
      'oldest_entry': _cacheTimestamps.isNotEmpty 
          ? _cacheTimestamps.values.reduce((a, b) => a.isBefore(b) ? a : b).toIso8601String()
          : null,
    };
  }
}