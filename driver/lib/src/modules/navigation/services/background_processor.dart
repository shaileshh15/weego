import 'dart:isolate';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import '../bloc/driver_navigation_bloc.dart';

/// Data class for route processing in isolate
class RouteProcessingData {
  final List<NavigationLocation> polylinePoints;
  final List<Stop> stops;
  final Location currentLocation;
  final bool hasCompletedStops;
  
  const RouteProcessingData({
    required this.polylinePoints,
    required this.stops,
    required this.currentLocation,
    required this.hasCompletedStops,
  });
  
  Map<String, dynamic> toJson() => {
    'polylinePoints': polylinePoints.map((p) => {'lat': p.lat, 'lng': p.lng}).toList(),
    'stops': stops.map((s) => {
      'id': s.id,
      'latitude': s.latitude,
      'longitude': s.longitude,
      'completed': s.completed,
      'name': s.name,
    }).toList(),
    'currentLocation': {
      'latitude': currentLocation.latitude,
      'longitude': currentLocation.longitude,
    },
    'hasCompletedStops': hasCompletedStops,
  };
  
  factory RouteProcessingData.fromJson(Map<String, dynamic> json) {
    return RouteProcessingData(
      polylinePoints: (json['polylinePoints'] as List)
          .map((p) => NavigationLocation(lat: p['lat'], lng: p['lng']))
          .toList(),
      stops: (json['stops'] as List)
          .map((s) => Stop(
            id: s['id'],
            latitude: s['latitude'],
            longitude: s['longitude'],
            completed: s['completed'],
            name: s['name'],
            studentsCount: 0,
          ))
          .toList(),
      currentLocation: Location(
        latitude: json['currentLocation']['latitude'],
        longitude: json['currentLocation']['longitude'],
      ),
      hasCompletedStops: json['hasCompletedStops'],
    );
  }
}

/// Result from background route processing
class RouteProcessingResult {
  final List<RouteSegmentData> segments;
  final int processingTimeMs;
  final String processingStrategy;
  
  const RouteProcessingResult({
    required this.segments,
    required this.processingTimeMs,
    required this.processingStrategy,
  });
  
  Map<String, dynamic> toJson() => {
    'segments': segments.map((s) => {
      'points': s.points.map((p) => {'lat': p.latitude, 'lng': p.longitude}).toList(),
      'color': s.color.value,
      'opacity': s.opacity,
      'width': s.width,
      'patterns': s.patterns.map((p) => p).toList(),
      'type': s.type,
      'description': s.description,
    }).toList(),
    'processingTimeMs': processingTimeMs,
    'processingStrategy': processingStrategy,
  };
  
  factory RouteProcessingResult.fromJson(Map<String, dynamic> json) {
    return RouteProcessingResult(
      segments: (json['segments'] as List)
          .map((s) => RouteSegmentData(
            points: (s['points'] as List)
                .map((p) => gmaps.LatLng(p['lat'], p['lng']))
                .toList(),
            color: Color(s['color']),
            opacity: s['opacity'],
            width: s['width'],
            patterns: (s['patterns'] as List)
                .map((p) => gmaps.PatternItem.dash(p))
                .toList(),
            type: s['type'],
            description: s['description'],
          ))
          .toList(),
      processingTimeMs: json['processingTimeMs'],
      processingStrategy: json['processingStrategy'],
    );
  }
}

/// Background processor for heavy navigation calculations
class BackgroundProcessor with LogMixin {
  static const int MAX_CONCURRENT_TASKS = 2;
  static const Duration TASK_TIMEOUT = Duration(seconds: 10);
  
  final Map<String, Completer<RouteProcessingResult>> _pendingTasks = {};
  int _activeTaskCount = 0;
  
  /// Process route segments in background isolate
  Future<RouteProcessingResult> processRouteSegments(
    RouteProcessingData data,
    {String? taskId}
  ) async {
    taskId ??= 'route_${DateTime.now().millisecondsSinceEpoch}';
    
    // Check if we're at capacity
    if (_activeTaskCount >= MAX_CONCURRENT_TASKS) {
      logD('🚫 Background processor at capacity, processing on main thread');
      return _processOnMainThread(data);
    }
    
    // Check for duplicate tasks
    if (_pendingTasks.containsKey(taskId)) {
      logD('⏭️ Task $taskId already pending, returning existing future');
      return _pendingTasks[taskId]!.future;
    }
    
    final completer = Completer<RouteProcessingResult>();
    _pendingTasks[taskId] = completer;
    _activeTaskCount++;
    
    logD('🔄 Starting background route processing: $taskId');
    
    try {
      // Process in isolate with timeout
      final result = await compute(_routeProcessingIsolate, data.toJson())
          .timeout(TASK_TIMEOUT);
      
      final processedResult = RouteProcessingResult.fromJson(result);
      logD('✅ Background processing completed: $taskId (${processedResult.processingTimeMs}ms)');
      
      completer.complete(processedResult);
      return processedResult;
      
    } catch (e) {
      logE('❌ Background processing failed: $taskId - $e');
      
      // Fallback to main thread processing
      final fallbackResult = _processOnMainThread(data);
      completer.complete(fallbackResult);
      return fallbackResult;
      
    } finally {
      _pendingTasks.remove(taskId);
      _activeTaskCount--;
    }
  }
  
  /// Fallback processing on main thread
  RouteProcessingResult _processOnMainThread(RouteProcessingData data) {
    logD('🔄 Processing route segments on main thread (fallback)');
    final stopwatch = Stopwatch()..start();
    
    final segments = <RouteSegmentData>[];
    
    // Convert to display format
    final polylinePoints = data.polylinePoints
        .map((point) => gmaps.LatLng(point.lat, point.lng))
        .toList();
    
    // Add completed stop segments
    _addCompletedStopSegments(segments, data.stops);
    
    // Add current navigation segment
    _addCurrentNavigationSegment(segments, data.stops, polylinePoints, data.currentLocation);
    
    stopwatch.stop();
    
    return RouteProcessingResult(
      segments: segments,
      processingTimeMs: stopwatch.elapsedMilliseconds,
      processingStrategy: 'main_thread_fallback',
    );
  }
  
  void _addCompletedStopSegments(List<RouteSegmentData> segments, List<Stop> stops) {
    final completedStops = stops.where((stop) => stop.completed).toList();
    
    if (completedStops.length < 2) return;
    
    for (int i = 0; i < completedStops.length - 1; i++) {
      final fromStop = completedStops[i];
      final toStop = completedStops[i + 1];
      
      segments.add(RouteSegmentData(
        points: [
          gmaps.LatLng(fromStop.latitude, fromStop.longitude),
          gmaps.LatLng(toStop.latitude, toStop.longitude),
        ],
        color: const Color(0xFF4CAF50), // Green
        opacity: 0.7,
        width: 6,
        patterns: [gmaps.PatternItem.dash(20), gmaps.PatternItem.gap(10)],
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
    final nextUncompletedStop = stops.firstWhere(
      (stop) => !stop.completed,
      orElse: () => stops.last,
    );
    
    final currentLocationPoint = gmaps.LatLng(currentLocation.latitude, currentLocation.longitude);
    final nextStopPoint = gmaps.LatLng(nextUncompletedStop.latitude, nextUncompletedStop.longitude);
    
    // Simple route segment for current navigation
    segments.add(RouteSegmentData(
      points: [currentLocationPoint, nextStopPoint],
      color: const Color(0xFF2196F3), // Blue
      opacity: 1.0,
      width: 8,
      patterns: [],
      type: 'active_route',
      description: 'Current location → ${nextUncompletedStop.name}',
    ));
  }
  
  /// Cancel all pending tasks
  void cancelAllTasks() {
    logD('🛑 Cancelling all background processing tasks');
    
    for (final completer in _pendingTasks.values) {
      if (!completer.isCompleted) {
        completer.completeError('Task cancelled');
      }
    }
    
    _pendingTasks.clear();
    _activeTaskCount = 0;
  }
  
  /// Get processor statistics
  Map<String, dynamic> getStats() {
    return {
      'active_tasks': _activeTaskCount,
      'pending_tasks': _pendingTasks.length,
      'max_concurrent': MAX_CONCURRENT_TASKS,
      'task_timeout_seconds': TASK_TIMEOUT.inSeconds,
    };
  }
}

/// Isolate function for route processing
Map<String, dynamic> _routeProcessingIsolate(Map<String, dynamic> jsonData) {
  final stopwatch = Stopwatch()..start();
  
  try {
    final data = RouteProcessingData.fromJson(jsonData);
    final segments = <Map<String, dynamic>>[];
    
    // Convert polyline points
    final polylinePoints = data.polylinePoints
        .map((point) => {'lat': point.lat, 'lng': point.lng})
        .toList();
    
    // Process completed stops
    final completedStops = data.stops.where((stop) => stop.completed).toList();
    
    if (completedStops.length >= 2) {
      for (int i = 0; i < completedStops.length - 1; i++) {
        final fromStop = completedStops[i];
        final toStop = completedStops[i + 1];
        
        segments.add({
          'points': [
            {'lat': fromStop.latitude, 'lng': fromStop.longitude},
            {'lat': toStop.latitude, 'lng': toStop.longitude},
          ],
          'color': 0xFF4CAF50, // Green
          'opacity': 0.7,
          'width': 6,
          'patterns': [20, 10],
          'type': 'completed_route',
          'description': '${fromStop.name} → ${toStop.name} (Completed)',
        });
      }
    }
    
    // Process current navigation segment
    final nextUncompletedStop = data.stops.firstWhere(
      (stop) => !stop.completed,
      orElse: () => data.stops.last,
    );
    
    segments.add({
      'points': [
        {'lat': data.currentLocation.latitude, 'lng': data.currentLocation.longitude},
        {'lat': nextUncompletedStop.latitude, 'lng': nextUncompletedStop.longitude},
      ],
      'color': 0xFF2196F3, // Blue
      'opacity': 1.0,
      'width': 8,
      'patterns': <int>[],
      'type': 'active_route',
      'description': 'Current location → ${nextUncompletedStop.name}',
    });
    
    stopwatch.stop();
    
    return {
      'segments': segments,
      'processingTimeMs': stopwatch.elapsedMilliseconds,
      'processingStrategy': 'background_isolate',
    };
    
  } catch (e) {
    stopwatch.stop();
    
    // Return minimal result on error
    return {
      'segments': <Map<String, dynamic>>[],
      'processingTimeMs': stopwatch.elapsedMilliseconds,
      'processingStrategy': 'isolate_error',
    };
  }
}