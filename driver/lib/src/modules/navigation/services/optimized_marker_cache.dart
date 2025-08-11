import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

class CachedMarker {
  final gmaps.BitmapDescriptor descriptor;
  final DateTime createdAt;
  final DateTime lastUsed;
  
  const CachedMarker(this.descriptor, this.createdAt, this.lastUsed);
  
  bool get isExpired {
    final now = DateTime.now();
    return now.difference(createdAt) > OptimizedMarkerCache.CACHE_DURATION ||
           now.difference(lastUsed) > OptimizedMarkerCache.IDLE_DURATION;
  }
  
  CachedMarker updateLastUsed() {
    return CachedMarker(descriptor, createdAt, DateTime.now());
  }
}

class OptimizedMarkerCache {
  static const int MAX_CACHE_SIZE = 50;
  static const Duration CACHE_DURATION = Duration(minutes: 30);
  static const Duration IDLE_DURATION = Duration(minutes: 10);
  
  final Map<String, CachedMarker> _cache = {};
  DateTime _lastCleanup = DateTime.now();
  static const Duration CLEANUP_INTERVAL = Duration(minutes: 5);
  
  gmaps.BitmapDescriptor? get(String key) {
    _performPeriodicCleanup();
    
    final cached = _cache[key];
    if (cached == null || cached.isExpired) {
      _cache.remove(key);
      return null;
    }
    
    // Update last used timestamp
    _cache[key] = cached.updateLastUsed();
    return cached.descriptor;
  }
  
  void put(String key, gmaps.BitmapDescriptor descriptor) {
    _performPeriodicCleanup();
    _evictOldEntries();
    
    final now = DateTime.now();
    _cache[key] = CachedMarker(descriptor, now, now);
  }
  
  void _performPeriodicCleanup() {
    final now = DateTime.now();
    if (now.difference(_lastCleanup) > CLEANUP_INTERVAL) {
      _cleanupExpiredEntries();
      _lastCleanup = now;
    }
  }
  
  void _cleanupExpiredEntries() {
    _cache.removeWhere((key, cached) => cached.isExpired);
  }
  
  void _evictOldEntries() {
    if (_cache.length >= MAX_CACHE_SIZE) {
      // First, remove expired entries
      _cleanupExpiredEntries();
      
      // If still over limit, remove least recently used
      if (_cache.length >= MAX_CACHE_SIZE) {
        final sortedEntries = _cache.entries.toList()
          ..sort((a, b) => a.value.lastUsed.compareTo(b.value.lastUsed));
        
        final toRemove = sortedEntries.take(_cache.length - MAX_CACHE_SIZE + 10);
        for (final entry in toRemove) {
          _cache.remove(entry.key);
        }
      }
    }
  }
  
  void clear() {
    _cache.clear();
  }
  
  int get size => _cache.length;
  
  Map<String, String> getCacheStats() {
    final now = DateTime.now();
    final activeCount = _cache.values.where((c) => !c.isExpired).length;
    final expiredCount = _cache.length - activeCount;
    
    return {
      'total_entries': _cache.length.toString(),
      'active_entries': activeCount.toString(),
      'expired_entries': expiredCount.toString(),
      'cache_utilization': '${(activeCount / MAX_CACHE_SIZE * 100).toStringAsFixed(1)}%',
      'last_cleanup': _lastCleanup.toIso8601String(),
    };
  }
}