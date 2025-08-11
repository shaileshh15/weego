import 'dart:async';
import 'dart:collection';
import 'package:shared/shared.dart';

/// Performance metrics data class
class PerformanceMetrics {
  final String operation;
  final int durationMs;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;
  final bool success;
  
  const PerformanceMetrics({
    required this.operation,
    required this.durationMs,
    required this.timestamp,
    this.metadata = const {},
    this.success = true,
  });
  
  Map<String, dynamic> toJson() => {
    'operation': operation,
    'durationMs': durationMs,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
    'success': success,
  };
}

/// Performance monitoring service for navigation operations
class PerformanceMonitor with LogMixin {
  static const int MAX_METRICS_HISTORY = 1000;
  static const Duration REPORT_INTERVAL = Duration(minutes: 5);
  static const Duration CLEANUP_INTERVAL = Duration(minutes: 30);
  
  final Queue<PerformanceMetrics> _metricsHistory = Queue<PerformanceMetrics>();
  final Map<String, List<int>> _operationTimes = {};
  final Map<String, int> _operationCounts = {};
  final Map<String, int> _errorCounts = {};
  
  Timer? _reportTimer;
  Timer? _cleanupTimer;
  DateTime _sessionStart = DateTime.now();
  
  /// Start performance monitoring
  void startMonitoring() {
    _sessionStart = DateTime.now();
    
    // Periodic performance reports
    _reportTimer = Timer.periodic(REPORT_INTERVAL, (_) {
      _generatePerformanceReport();
    });
    
    // Cleanup old metrics
    _cleanupTimer = Timer.periodic(CLEANUP_INTERVAL, (_) {
      _cleanupOldMetrics();
    });
    
    logD('📊 Performance monitoring started');
  }
  
  /// Stop performance monitoring
  void stopMonitoring() {
    _reportTimer?.cancel();
    _cleanupTimer?.cancel();
    
    logD('📊 Performance monitoring stopped');
    logD('📈 Final session metrics: ${getSessionSummary()}');
  }
  
  /// Record a performance metric
  void recordMetric(
    String operation,
    int durationMs, {
    Map<String, dynamic> metadata = const {},
    bool success = true,
  }) {
    final metric = PerformanceMetrics(
      operation: operation,
      durationMs: durationMs,
      timestamp: DateTime.now(),
      metadata: metadata,
      success: success,
    );
    
    _addMetric(metric);
    
    // Log slow operations
    if (durationMs > _getSlowThreshold(operation)) {
      logD('🐌 Slow operation detected: $operation took ${durationMs}ms');
      if (metadata.isNotEmpty) {
        logD('📋 Metadata: $metadata');
      }
    }
  }
  
  /// Time an operation and record metrics
  Future<T> timeOperation<T>(
    String operation,
    Future<T> Function() task, {
    Map<String, dynamic> metadata = const {},
  }) async {
    final stopwatch = Stopwatch()..start();
    bool success = true;
    
    try {
      final result = await task();
      return result;
    } catch (e) {
      success = false;
      _errorCounts[operation] = (_errorCounts[operation] ?? 0) + 1;
      rethrow;
    } finally {
      stopwatch.stop();
      recordMetric(
        operation,
        stopwatch.elapsedMilliseconds,
        metadata: metadata,
        success: success,
      );
    }
  }
  
  /// Time a synchronous operation
  T timeSync<T>(
    String operation,
    T Function() task, {
    Map<String, dynamic> metadata = const {},
  }) {
    final stopwatch = Stopwatch()..start();
    bool success = true;
    
    try {
      final result = task();
      return result;
    } catch (e) {
      success = false;
      _errorCounts[operation] = (_errorCounts[operation] ?? 0) + 1;
      rethrow;
    } finally {
      stopwatch.stop();
      recordMetric(
        operation,
        stopwatch.elapsedMilliseconds,
        metadata: metadata,
        success: success,
      );
    }
  }
  
  void _addMetric(PerformanceMetrics metric) {
    // Add to history
    _metricsHistory.add(metric);
    if (_metricsHistory.length > MAX_METRICS_HISTORY) {
      _metricsHistory.removeFirst();
    }
    
    // Update operation statistics
    _operationTimes[metric.operation] ??= [];
    _operationTimes[metric.operation]!.add(metric.durationMs);
    
    _operationCounts[metric.operation] = (_operationCounts[metric.operation] ?? 0) + 1;
  }
  
  int _getSlowThreshold(String operation) {
    switch (operation) {
      case 'route_calculation':
        return 3000; // 3 seconds
      case 'location_processing':
        return 100; // 100ms
      case 'route_segment_calculation':
        return 500; // 500ms
      case 'background_processing':
        return 2000; // 2 seconds
      case 'marker_creation':
        return 200; // 200ms
      default:
        return 1000; // 1 second
    }
  }
  
  /// Generate performance report
  void _generatePerformanceReport() {
    final report = getSessionSummary();
    logD('📊 Performance Report:');
    logD('   Session Duration: ${report['sessionDurationMinutes']} minutes');
    logD('   Total Operations: ${report['totalOperations']}');
    logD('   Average Response Time: ${report['averageResponseTime']}ms');
    logD('   Error Rate: ${report['errorRate']}%');
    
    // Log slow operations
    final slowOperations = report['slowOperations'] as Map<String, dynamic>;
    if (slowOperations.isNotEmpty) {
      logD('🐌 Slow Operations:');
      slowOperations.forEach((op, avg) {
        logD('   $op: ${avg}ms average');
      });
    }
    
    // Log top operations by frequency
    final topOps = _getTopOperations(5);
    if (topOps.isNotEmpty) {
      logD('🔝 Top Operations:');
      for (final entry in topOps.entries) {
        logD('   ${entry.key}: ${entry.value} times');
      }
    }
  }
  
  /// Get session performance summary
  Map<String, dynamic> getSessionSummary() {
    final sessionDuration = DateTime.now().difference(_sessionStart);
    final totalOps = _metricsHistory.length;
    final totalErrors = _errorCounts.values.fold(0, (sum, count) => sum + count);
    
    double avgResponseTime = 0.0;
    if (_metricsHistory.isNotEmpty) {
      final totalTime = _metricsHistory
          .map((m) => m.durationMs)
          .reduce((a, b) => a + b);
      avgResponseTime = totalTime / _metricsHistory.length;
    }
    
    return {
      'sessionDurationMinutes': sessionDuration.inMinutes,
      'sessionDurationMs': sessionDuration.inMilliseconds,
      'totalOperations': totalOps,
      'totalErrors': totalErrors,
      'errorRate': totalOps > 0 ? (totalErrors / totalOps * 100).toStringAsFixed(2) : '0.00',
      'averageResponseTime': avgResponseTime.toStringAsFixed(1),
      'operationBreakdown': _getOperationBreakdown(),
      'slowOperations': _getSlowOperations(),
      'memoryMetrics': _getMemoryMetrics(),
      'topOperations': _getTopOperations(10),
    };
  }
  
  /// Get detailed operation breakdown
  Map<String, dynamic> _getOperationBreakdown() {
    final breakdown = <String, dynamic>{};
    
    for (final operation in _operationTimes.keys) {
      final times = _operationTimes[operation]!;
      if (times.isEmpty) continue;
      
      times.sort();
      final count = times.length;
      final sum = times.reduce((a, b) => a + b);
      final avg = sum / count;
      final median = times[count ~/ 2];
      final p95 = times[(count * 0.95).floor()];
      final min = times.first;
      final max = times.last;
      
      breakdown[operation] = {
        'count': count,
        'average': avg.toStringAsFixed(1),
        'median': median,
        'p95': p95,
        'min': min,
        'max': max,
        'total': sum,
        'errors': _errorCounts[operation] ?? 0,
      };
    }
    
    return breakdown;
  }
  
  /// Get operations that are consistently slow
  Map<String, String> _getSlowOperations() {
    final slowOps = <String, String>{};
    
    for (final operation in _operationTimes.keys) {
      final times = _operationTimes[operation]!;
      if (times.isEmpty) continue;
      
      final avg = times.reduce((a, b) => a + b) / times.length;
      final threshold = _getSlowThreshold(operation);
      
      if (avg > threshold) {
        slowOps[operation] = avg.toStringAsFixed(1);
      }
    }
    
    return slowOps;
  }
  
  /// Get top operations by frequency
  Map<String, int> _getTopOperations(int limit) {
    final sortedOps = _operationCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final result = <String, int>{};
    final actualLimit = limit.clamp(0, sortedOps.length);
    
    for (int i = 0; i < actualLimit; i++) {
      result[sortedOps[i].key] = sortedOps[i].value;
    }
    
    return result;
  }
  
  /// Get memory-related metrics (placeholder for actual implementation)
  Map<String, dynamic> _getMemoryMetrics() {
    return {
      'metricsHistorySize': _metricsHistory.length,
      'operationTypesTracked': _operationTimes.length,
      'estimatedMemoryUsageKB': (_metricsHistory.length * 0.1).toStringAsFixed(1),
    };
  }
  
  /// Clean up old metrics to prevent memory leaks
  void _cleanupOldMetrics() {
    final cutoff = DateTime.now().subtract(const Duration(hours: 2));
    
    // Remove old metrics
    while (_metricsHistory.isNotEmpty && 
           _metricsHistory.first.timestamp.isBefore(cutoff)) {
      _metricsHistory.removeFirst();
    }
    
    // Clean up operation times (keep only recent data)
    for (final operation in _operationTimes.keys.toList()) {
      final times = _operationTimes[operation]!;
      if (times.length > 100) {
        // Keep only the most recent 100 measurements
        _operationTimes[operation] = times.skip(times.length - 100).toList();
      }
    }
    
    logD('🧹 Performance metrics cleanup completed');
  }
  
  /// Get performance alerts based on thresholds
  List<String> getPerformanceAlerts() {
    final alerts = <String>[];
    
    // Check error rate
    final totalOps = _metricsHistory.length;
    final totalErrors = _errorCounts.values.fold(0, (sum, count) => sum + count);
    if (totalOps > 50 && (totalErrors / totalOps) > 0.05) { // 5% error rate
      alerts.add('High error rate detected: ${(totalErrors / totalOps * 100).toStringAsFixed(1)}%');
    }
    
    // Check slow operations
    for (final operation in _operationTimes.keys) {
      final times = _operationTimes[operation]!;
      if (times.length >= 10) {
        final recentTimes = times.skip(times.length - 10).toList();
        final avg = recentTimes.reduce((a, b) => a + b) / recentTimes.length;
        final threshold = _getSlowThreshold(operation);
        
        if (avg > threshold * 1.5) { // 50% over threshold
          alerts.add('Operation $operation is consistently slow: ${avg.toStringAsFixed(0)}ms average');
        }
      }
    }
    
    // Check memory usage
    if (_metricsHistory.length > MAX_METRICS_HISTORY * 0.9) {
      alerts.add('Metrics history approaching maximum size');
    }
    
    return alerts;
  }
  
  /// Export metrics for external analysis
  Map<String, dynamic> exportMetrics({int? limitRecords}) {
    final recordsToExport = limitRecords != null 
        ? _metricsHistory.skip(_metricsHistory.length - limitRecords.clamp(0, _metricsHistory.length))
        : _metricsHistory;
    
    return {
      'sessionStart': _sessionStart.toIso8601String(),
      'exportTime': DateTime.now().toIso8601String(),
      'summary': getSessionSummary(),
      'metrics': recordsToExport.map((m) => m.toJson()).toList(),
      'alerts': getPerformanceAlerts(),
    };
  }
}