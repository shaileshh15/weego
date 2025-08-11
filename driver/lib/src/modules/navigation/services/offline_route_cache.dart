import 'dart:async';
import 'dart:convert';
import 'dart:io';
// import 'package:path_provider/path_provider.dart';
import 'package:shared/shared.dart';
import 'package:domain/domain.dart';

/// Cached route data for offline usage
class CachedRouteData {
  final String routeId;
  final NavigationRoute route;
  final List<Stop> stops;
  final DateTime cachedAt;
  final DateTime expiresAt;
  final String tripId;
  final Map<String, dynamic> metadata;
  
  const CachedRouteData({
    required this.routeId,
    required this.route,
    required this.stops,
    required this.cachedAt,
    required this.expiresAt,
    required this.tripId,
    this.metadata = const {},
  });
  
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isExpired && route.polylinePoints.isNotEmpty;
  
  Map<String, dynamic> toJson() => {
    'routeId': routeId,
    'route': {
      'steps': route.steps.map((s) => {
        'instruction': s.instruction,
        'distance': s.distance,
        'duration': s.duration,
        'maneuver': s.maneuver,
        'startLocation': s.startLocation != null ? {
          'lat': s.startLocation!.lat,
          'lng': s.startLocation!.lng,
        } : null,
        'endLocation': s.endLocation != null ? {
          'lat': s.endLocation!.lat,
          'lng': s.endLocation!.lng,
        } : null,
      }).toList(),
      'polylinePoints': route.polylinePoints.map((p) => {
        'lat': p.lat,
        'lng': p.lng,
      }).toList(),
      'totalDistance': route.totalDistance,
      'totalDuration': route.totalDuration,
      'summary': route.summary,
    },
    'stops': stops.map((s) => {
      'id': s.id,
      'latitude': s.latitude,
      'longitude': s.longitude,
      'name': s.name,
      'completed': s.completed,
      'studentsCount': s.studentsCount,
    }).toList(),
    'cachedAt': cachedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'tripId': tripId,
    'metadata': metadata,
  };
  
  factory CachedRouteData.fromJson(Map<String, dynamic> json) {
    final routeJson = json['route'] as Map<String, dynamic>;
    
    return CachedRouteData(
      routeId: json['routeId'],
      route: NavigationRoute(
        steps: (routeJson['steps'] as List).map((s) => NavigationDirection(
          instruction: s['instruction'] ?? '',
          distance: (s['distance'] as num?)?.toDouble() ?? 0.0,
          duration: s['duration'] ?? 0,
          maneuver: s['maneuver'] ?? '',
          startLocation: s['startLocation'] != null 
              ? NavigationLocation(
                  lat: s['startLocation']['lat'], 
                  lng: s['startLocation']['lng']
                )
              : null,
          endLocation: s['endLocation'] != null 
              ? NavigationLocation(
                  lat: s['endLocation']['lat'], 
                  lng: s['endLocation']['lng']
                )
              : null,
        )).toList(),
        polylinePoints: (routeJson['polylinePoints'] as List)
            .map((p) => NavigationLocation(lat: p['lat'], lng: p['lng']))
            .toList(),
        totalDistance: (routeJson['totalDistance'] as num?)?.toDouble() ?? 0.0,
        totalDuration: routeJson['totalDuration'] ?? 0,
        summary: routeJson['summary'] ?? '',
      ),
      stops: (json['stops'] as List).map((s) => Stop(
        id: s['id'],
        latitude: (s['latitude'] as num).toDouble(),
        longitude: (s['longitude'] as num).toDouble(),
        name: s['name'],
        completed: s['completed'] ?? false,
        studentsCount: s['studentsCount'] ?? 0,
      )).toList(),
      cachedAt: DateTime.parse(json['cachedAt']),
      expiresAt: DateTime.parse(json['expiresAt']),
      tripId: json['tripId'],
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }
}

/// Offline route caching service for navigation
class OfflineRouteCache with LogMixin {
  static const String CACHE_FILE_NAME = 'offline_routes_cache.json';
  static const Duration DEFAULT_CACHE_DURATION = Duration(hours: 24);
  static const int MAX_CACHED_ROUTES = 50;
  static const int MAX_CACHE_SIZE_MB = 10;
  
  final Map<String, CachedRouteData> _memoryCache = {};
  String? _cacheFilePath;
  Timer? _cleanupTimer;
  bool _isInitialized = false;
  
  /// Initialize the offline cache
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Use a fallback directory since path_provider might not be available
      _cacheFilePath = '/tmp/$CACHE_FILE_NAME'; // Fallback path
      
      await _loadCacheFromDisk();
      _startPeriodicCleanup();
      
      _isInitialized = true;
      logD('📱 Offline route cache initialized: ${_memoryCache.length} routes loaded');
    } catch (e) {
      logE('❌ Failed to initialize offline route cache: $e');
    }
  }
  
  /// Cache a route for offline usage
  Future<void> cacheRoute(
    String routeId,
    NavigationRoute route,
    List<Stop> stops,
    String tripId, {
    Duration? cacheDuration,
    Map<String, dynamic> metadata = const {},
  }) async {
    if (!_isInitialized) await initialize();
    
    final duration = cacheDuration ?? DEFAULT_CACHE_DURATION;
    final cachedRoute = CachedRouteData(
      routeId: routeId,
      route: route,
      stops: stops,
      cachedAt: DateTime.now(),
      expiresAt: DateTime.now().add(duration),
      tripId: tripId,
      metadata: metadata,
    );
    
    _memoryCache[routeId] = cachedRoute;
    
    // Cleanup if over limits
    await _enforceStorageLimits();
    
    // Persist to disk
    await _saveCacheToDisk();
    
    logD('💾 Route cached offline: $routeId (expires in ${duration.inHours}h)');
  }
  
  /// Retrieve a cached route
  Future<CachedRouteData?> getCachedRoute(String routeId) async {
    if (!_isInitialized) await initialize();
    
    final cachedRoute = _memoryCache[routeId];
    
    if (cachedRoute == null) {
      logD('❌ Route not found in offline cache: $routeId');
      return null;
    }
    
    if (cachedRoute.isExpired) {
      logD('⏰ Cached route expired, removing: $routeId');
      await removeCachedRoute(routeId);
      return null;
    }
    
    if (!cachedRoute.isValid) {
      logD('❌ Cached route is invalid, removing: $routeId');
      await removeCachedRoute(routeId);
      return null;
    }
    
    logD('✅ Route retrieved from offline cache: $routeId');
    return cachedRoute;
  }
  
  /// Remove a specific cached route
  Future<void> removeCachedRoute(String routeId) async {
    if (!_isInitialized) await initialize();
    
    _memoryCache.remove(routeId);
    await _saveCacheToDisk();
    
    logD('🗑️ Route removed from offline cache: $routeId');
  }
  
  /// Get all cached routes for a trip
  Future<List<CachedRouteData>> getCachedRoutesForTrip(String tripId) async {
    if (!_isInitialized) await initialize();
    
    final routes = _memoryCache.values
        .where((route) => route.tripId == tripId && route.isValid)
        .toList();
    
    logD('📋 Found ${routes.length} cached routes for trip: $tripId');
    return routes;
  }
  
  /// Check if offline routes are available for a trip
  Future<bool> hasOfflineRoutesForTrip(String tripId) async {
    final routes = await getCachedRoutesForTrip(tripId);
    return routes.isNotEmpty;
  }
  
  /// Clear all cached routes
  Future<void> clearAllCache() async {
    if (!_isInitialized) await initialize();
    
    _memoryCache.clear();
    
    if (_cacheFilePath != null) {
      final file = File(_cacheFilePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    
    logD('🧹 All offline route cache cleared');
  }
  
  /// Clear expired routes
  Future<void> clearExpiredRoutes() async {
    if (!_isInitialized) await initialize();
    
    final expiredRoutes = _memoryCache.keys
        .where((key) => _memoryCache[key]!.isExpired)
        .toList();
    
    for (final routeId in expiredRoutes) {
      _memoryCache.remove(routeId);
    }
    
    if (expiredRoutes.isNotEmpty) {
      await _saveCacheToDisk();
      logD('🧹 Cleared ${expiredRoutes.length} expired routes from offline cache');
    }
  }
  
  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    final now = DateTime.now();
    final validRoutes = _memoryCache.values.where((r) => r.isValid).length;
    final expiredRoutes = _memoryCache.values.where((r) => r.isExpired).length;
    
    // Calculate cache age distribution
    final ageDistribution = <String, int>{};
    for (final route in _memoryCache.values) {
      final ageHours = now.difference(route.cachedAt).inHours;
      final ageGroup = ageHours < 1 ? '<1h' : 
                     ageHours < 6 ? '1-6h' :
                     ageHours < 24 ? '6-24h' : '>24h';
      ageDistribution[ageGroup] = (ageDistribution[ageGroup] ?? 0) + 1;
    }
    
    // Calculate estimated size
    final estimatedSizeKB = _memoryCache.length * 5; // Rough estimate: 5KB per route
    
    return {
      'totalRoutes': _memoryCache.length,
      'validRoutes': validRoutes,
      'expiredRoutes': expiredRoutes,
      'maxRoutes': MAX_CACHED_ROUTES,
      'utilizationPercent': (_memoryCache.length / MAX_CACHED_ROUTES * 100).round(),
      'estimatedSizeKB': estimatedSizeKB,
      'maxSizeKB': MAX_CACHE_SIZE_MB * 1024,
      'ageDistribution': ageDistribution,
      'isInitialized': _isInitialized,
      'cacheFilePath': _cacheFilePath,
    };
  }
  
  /// Load cache from disk
  Future<void> _loadCacheFromDisk() async {
    if (_cacheFilePath == null) return;
    
    final file = File(_cacheFilePath!);
    if (!await file.exists()) return;
    
    try {
      final content = await file.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;
      
      final routes = jsonData['routes'] as Map<String, dynamic>;
      _memoryCache.clear();
      
      for (final entry in routes.entries) {
        try {
          final cachedRoute = CachedRouteData.fromJson(entry.value);
          if (cachedRoute.isValid) {
            _memoryCache[entry.key] = cachedRoute;
          }
        } catch (e) {
          logD('⚠️ Failed to load cached route ${entry.key}: $e');
        }
      }
      
      logD('📂 Loaded ${_memoryCache.length} routes from disk cache');
    } catch (e) {
      logE('❌ Failed to load cache from disk: $e');
    }
  }
  
  /// Save cache to disk
  Future<void> _saveCacheToDisk() async {
    if (_cacheFilePath == null) return;
    
    try {
      final cacheData = {
        'version': '1.0',
        'lastUpdated': DateTime.now().toIso8601String(),
        'routes': _memoryCache.map((key, value) => MapEntry(key, value.toJson())),
      };
      
      final file = File(_cacheFilePath!);
      await file.writeAsString(jsonEncode(cacheData));
      
      // logD('💾 Cache saved to disk: ${_memoryCache.length} routes');
    } catch (e) {
      logE('❌ Failed to save cache to disk: $e');
    }
  }
  
  /// Enforce storage limits
  Future<void> _enforceStorageLimits() async {
    // Check route count limit
    if (_memoryCache.length > MAX_CACHED_ROUTES) {
      final sortedRoutes = _memoryCache.entries.toList()
        ..sort((a, b) => a.value.cachedAt.compareTo(b.value.cachedAt));
      
      final toRemove = _memoryCache.length - MAX_CACHED_ROUTES;
      for (int i = 0; i < toRemove; i++) {
        _memoryCache.remove(sortedRoutes[i].key);
      }
      
      logD('🧹 Removed $toRemove old routes due to count limit');
    }
    
    // Note: Size limit is estimated - in production you'd want more accurate measurement
    final estimatedSizeKB = _memoryCache.length * 5;
    if (estimatedSizeKB > MAX_CACHE_SIZE_MB * 1024) {
      // Remove oldest 20% of routes
      final sortedRoutes = _memoryCache.entries.toList()
        ..sort((a, b) => a.value.cachedAt.compareTo(b.value.cachedAt));
      
      final toRemove = (_memoryCache.length * 0.2).ceil();
      for (int i = 0; i < toRemove; i++) {
        _memoryCache.remove(sortedRoutes[i].key);
      }
      
      logD('🧹 Removed $toRemove old routes due to size limit');
    }
  }
  
  /// Start periodic cleanup of expired routes
  void _startPeriodicCleanup() {
    _cleanupTimer = Timer.periodic(const Duration(hours: 1), (_) {
      clearExpiredRoutes();
    });
  }
  
  /// Dispose resources
  void dispose() {
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
    logD('🔌 Offline route cache disposed');
  }
  
  /// Pre-cache routes for a trip (for better offline experience)
  Future<void> precacheRoutesForTrip(
    String tripId,
    List<Stop> stops,
    NavigationRoute mainRoute,
  ) async {
    logD('🎯 Pre-caching routes for trip: $tripId');
    
    // Cache the main route
    await cacheRoute(
      '${tripId}_main',
      mainRoute,
      stops,
      tripId,
      metadata: {'type': 'main_route', 'precached': true},
    );
    
    // Pre-cache alternative routes for different completion states
    // This is a simplified version - in production you might want to cache
    // routes for different combinations of completed stops
    final uncompletedStops = stops.where((s) => !s.completed).toList();
    if (uncompletedStops.length > 1) {
      // Cache a route with first stop completed
      await cacheRoute(
        '${tripId}_first_completed',
        mainRoute, // In practice, you'd calculate an actual alternative route
        uncompletedStops.skip(1).toList(),
        tripId,
        metadata: {'type': 'alternative_route', 'precached': true},
      );
    }
    
    logD('✅ Pre-caching completed for trip: $tripId');
  }
}