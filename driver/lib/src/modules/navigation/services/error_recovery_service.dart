import 'dart:async';
import 'dart:math';
import 'package:shared/shared.dart';
import 'package:domain/domain.dart';

/// Error severity levels
enum ErrorSeverity {
  low,     // Minor issues that don't affect core functionality
  medium,  // Issues that degrade experience but allow continuation
  high,    // Serious issues that require immediate attention
  critical // Fatal errors that require system restart
}

/// Recovery action types
enum RecoveryAction {
  retry,
  fallback,
  reset,
  restart,
  ignore,
  escalate
}

/// Error recovery strategy
class RecoveryStrategy {
  final RecoveryAction action;
  final Duration delay;
  final int maxRetries;
  final String description;
  final Future<bool> Function()? customRecovery;
  
  const RecoveryStrategy({
    required this.action,
    this.delay = const Duration(seconds: 1),
    this.maxRetries = 3,
    required this.description,
    this.customRecovery,
  });
}

/// Error information for tracking and recovery
class NavigationError {
  final String id;
  final String operation;
  final String message;
  final ErrorSeverity severity;
  final DateTime timestamp;
  final Map<String, dynamic> context;
  final StackTrace? stackTrace;
  final String? originalException;
  
  NavigationError({
    required this.operation,
    required this.message,
    required this.severity,
    this.context = const {},
    this.stackTrace,
    this.originalException,
  }) : id = _generateErrorId(),
       timestamp = DateTime.now();
  
  static String _generateErrorId() {
    final random = Random();
    return 'err_${DateTime.now().millisecondsSinceEpoch}_${random.nextInt(1000)}';
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'operation': operation,
    'message': message,
    'severity': severity.toString(),
    'timestamp': timestamp.toIso8601String(),
    'context': context,
    'originalException': originalException,
  };
}

/// Advanced error recovery service for navigation system
class ErrorRecoveryService with LogMixin {
  static const int MAX_ERROR_HISTORY = 100;
  static const Duration ERROR_RATE_WINDOW = Duration(minutes: 5);
  static const double CRITICAL_ERROR_RATE = 0.1; // 10% error rate in 5 minutes
  
  final List<NavigationError> _errorHistory = [];
  final Map<String, int> _operationRetryCount = {};
  final Map<String, DateTime> _lastRecoveryAttempt = {};
  final Map<String, RecoveryStrategy> _recoveryStrategies = {};
  
  // Callbacks for different recovery actions
  Function(String operation)? onRetryOperation;
  Function(String operation)? onFallbackMode;
  Function()? onSystemReset;
  Function()? onSystemRestart;
  Function(NavigationError error)? onErrorEscalation;
  
  /// Initialize the error recovery service
  void initialize({
    Function(String operation)? retryCallback,
    Function(String operation)? fallbackCallback,
    Function()? resetCallback,
    Function()? restartCallback,
    Function(NavigationError error)? escalationCallback,
  }) {
    onRetryOperation = retryCallback;
    onFallbackMode = fallbackCallback;
    onSystemReset = resetCallback;
    onSystemRestart = restartCallback;
    onErrorEscalation = escalationCallback;
    
    _setupDefaultRecoveryStrategies();
    logD('🛡️ Error recovery service initialized');
  }
  
  /// Record an error and attempt recovery
  Future<bool> handleError(
    String operation,
    dynamic error, {
    ErrorSeverity? severity,
    Map<String, dynamic> context = const {},
    StackTrace? stackTrace,
  }) async {
    // Determine severity if not provided
    severity ??= _determineSeverity(operation, error);
    
    final navigationError = NavigationError(
      operation: operation,
      message: error.toString(),
      severity: severity,
      context: context,
      stackTrace: stackTrace,
      originalException: error.toString(),
    );
    
    _addErrorToHistory(navigationError);
    
    logE('❌ Navigation error recorded: ${navigationError.id} - $operation: ${error.toString()}');
    
    // Check if system is in critical state
    if (_isSystemInCriticalState()) {
      logE('🚨 System in critical state - initiating emergency recovery');
      return await _handleCriticalState();
    }
    
    // Attempt recovery based on strategy
    return await _attemptRecovery(navigationError);
  }
  
  /// Set custom recovery strategy for an operation
  void setRecoveryStrategy(String operation, RecoveryStrategy strategy) {
    _recoveryStrategies[operation] = strategy;
    logD('🔧 Custom recovery strategy set for: $operation');
  }
  
  /// Get error statistics
  Map<String, dynamic> getErrorStats() {
    final now = DateTime.now();
    final recentWindow = now.subtract(ERROR_RATE_WINDOW);
    final recentErrors = _errorHistory.where((e) => e.timestamp.isAfter(recentWindow)).toList();
    
    // Count by severity
    final severityCounts = <String, int>{};
    for (final severity in ErrorSeverity.values) {
      severityCounts[severity.toString()] = recentErrors.where((e) => e.severity == severity).length;
    }
    
    // Count by operation
    final operationCounts = <String, int>{};
    for (final error in recentErrors) {
      operationCounts[error.operation] = (operationCounts[error.operation] ?? 0) + 1;
    }
    
    // Calculate error rate
    final totalOperationsEstimate = recentErrors.length * 10; // Rough estimate
    final errorRate = totalOperationsEstimate > 0 ? recentErrors.length / totalOperationsEstimate : 0.0;
    
    return {
      'totalErrors': _errorHistory.length,
      'recentErrors': recentErrors.length,
      'errorRate': (errorRate * 100).toStringAsFixed(2) + '%',
      'severityBreakdown': severityCounts,
      'operationBreakdown': operationCounts,
      'topProblematicOperations': _getTopProblematicOperations(),
      'systemStatus': _isSystemInCriticalState() ? 'CRITICAL' : 'STABLE',
      'recoverySuccess': _calculateRecoverySuccessRate(),
    };
  }
  
  /// Get recent errors for debugging
  List<NavigationError> getRecentErrors({int limit = 20}) {
    final sorted = _errorHistory.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(limit).toList();
  }
  
  /// Clear error history
  void clearErrorHistory() {
    _errorHistory.clear();
    _operationRetryCount.clear();
    _lastRecoveryAttempt.clear();
    logD('🧹 Error history cleared');
  }
  
  void _setupDefaultRecoveryStrategies() {
    // Location services
    _recoveryStrategies['location_update'] = RecoveryStrategy(
      action: RecoveryAction.retry,
      delay: Duration(seconds: 2),
      maxRetries: 5,
      description: 'Retry location update with exponential backoff',
    );
    
    _recoveryStrategies['location_permission'] = RecoveryStrategy(
      action: RecoveryAction.escalate,
      description: 'Escalate location permission issues to user',
    );
    
    // Route calculation
    _recoveryStrategies['route_calculation'] = RecoveryStrategy(
      action: RecoveryAction.retry,
      delay: Duration(seconds: 3),
      maxRetries: 3,
      description: 'Retry route calculation with fallback to cached route',
    );
    
    _recoveryStrategies['route_api_failure'] = RecoveryStrategy(
      action: RecoveryAction.fallback,
      description: 'Use offline cached routes when API fails',
    );
    
    // WebSocket connectivity
    _recoveryStrategies['websocket_connection'] = RecoveryStrategy(
      action: RecoveryAction.retry,
      delay: Duration(seconds: 5),
      maxRetries: 5,
      description: 'Retry WebSocket connection with exponential backoff',
    );
    
    // Navigation instructions
    _recoveryStrategies['instruction_generation'] = RecoveryStrategy(
      action: RecoveryAction.fallback,
      description: 'Use basic navigation instructions when advanced generation fails',
    );
    
    // System-level errors
    _recoveryStrategies['memory_pressure'] = RecoveryStrategy(
      action: RecoveryAction.reset,
      description: 'Reset caches and non-essential services',
    );
    
    _recoveryStrategies['critical_system_error'] = RecoveryStrategy(
      action: RecoveryAction.restart,
      description: 'Restart navigation system',
    );
  }
  
  ErrorSeverity _determineSeverity(String operation, dynamic error) {
    final errorMessage = error.toString().toLowerCase();
    
    // Critical errors
    if (errorMessage.contains('out of memory') ||
        errorMessage.contains('fatal') ||
        operation == 'critical_system_error') {
      return ErrorSeverity.critical;
    }
    
    // High severity errors
    if (errorMessage.contains('permission') ||
        errorMessage.contains('network') ||
        operation.contains('websocket') ||
        operation == 'route_calculation') {
      return ErrorSeverity.high;
    }
    
    // Medium severity errors
    if (operation.contains('location') ||
        operation.contains('instruction') ||
        errorMessage.contains('timeout')) {
      return ErrorSeverity.medium;
    }
    
    // Default to low severity
    return ErrorSeverity.low;
  }
  
  void _addErrorToHistory(NavigationError error) {
    _errorHistory.add(error);
    
    // Maintain history size limit
    if (_errorHistory.length > MAX_ERROR_HISTORY) {
      _errorHistory.removeAt(0);
    }
    
    // Log error pattern detection
    _detectErrorPatterns(error);
  }
  
  void _detectErrorPatterns(NavigationError error) {
    // Check for rapid consecutive errors in same operation
    final recentSameOperation = _errorHistory
        .where((e) => e.operation == error.operation)
        .where((e) => DateTime.now().difference(e.timestamp) < Duration(minutes: 1))
        .length;
    
    if (recentSameOperation >= 3) {
      logD('⚠️ Rapid error pattern detected in operation: ${error.operation}');
    }
    
    // Check for error clustering
    final recentErrors = _errorHistory
        .where((e) => DateTime.now().difference(e.timestamp) < Duration(minutes: 2))
        .length;
    
    if (recentErrors >= 5) {
      logD('⚠️ Error clustering detected - system may be unstable');
    }
  }
  
  bool _isSystemInCriticalState() {
    final now = DateTime.now();
    final recentWindow = now.subtract(ERROR_RATE_WINDOW);
    final recentErrors = _errorHistory.where((e) => e.timestamp.isAfter(recentWindow));
    
    // Check critical error rate
    final criticalErrors = recentErrors.where((e) => e.severity == ErrorSeverity.critical).length;
    if (criticalErrors > 0) return true;
    
    // Check high severity error rate
    final highErrors = recentErrors.where((e) => e.severity == ErrorSeverity.high).length;
    if (highErrors > 3) return true;
    
    // Check overall error rate (estimated)
    final totalErrors = recentErrors.length;
    final estimatedOperations = totalErrors * 20; // Very rough estimate
    
    if (estimatedOperations > 50 && (totalErrors / estimatedOperations) > CRITICAL_ERROR_RATE) {
      return true;
    }
    
    return false;
  }
  
  Future<bool> _handleCriticalState() async {
    logE('🚨 CRITICAL STATE: Initiating emergency recovery procedures');
    
    // Try system reset first
    if (onSystemReset != null) {
      try {
        onSystemReset!();
        await Future.delayed(Duration(seconds: 2));
        
        // Clear some error history to give system a fresh start
        if (_errorHistory.length > 20) {
          _errorHistory.removeRange(0, _errorHistory.length - 20);
        }
        
        logD('✅ System reset completed');
        return true;
      } catch (e) {
        logE('❌ System reset failed: $e');
      }
    }
    
    // If reset fails, try restart
    if (onSystemRestart != null) {
      try {
        logE('🔄 Attempting system restart...');
        onSystemRestart!();
        return true;
      } catch (e) {
        logE('❌ System restart failed: $e');
      }
    }
    
    return false;
  }
  
  Future<bool> _attemptRecovery(NavigationError error) async {
    final strategy = _recoveryStrategies[error.operation] ?? 
                    _getDefaultStrategy(error.severity);
    
    final retryKey = error.operation;
    final currentRetries = _operationRetryCount[retryKey] ?? 0;
    
    logD('🔧 Attempting recovery for ${error.operation} (attempt ${currentRetries + 1}/${strategy.maxRetries})');
    
    switch (strategy.action) {
      case RecoveryAction.retry:
        if (currentRetries >= strategy.maxRetries) {
          logD('⚠️ Max retries exceeded for ${error.operation}, escalating');
          return await _escalateError(error);
        }
        
        _operationRetryCount[retryKey] = currentRetries + 1;
        _lastRecoveryAttempt[retryKey] = DateTime.now();
        
        // Apply exponential backoff
        final backoffDelay = Duration(
          milliseconds: strategy.delay.inMilliseconds * pow(2, currentRetries).round(),
        );
        
        await Future.delayed(backoffDelay);
        
        if (strategy.customRecovery != null) {
          return await strategy.customRecovery!();
        } else if (onRetryOperation != null) {
          onRetryOperation!(error.operation);
          return true;
        }
        break;
        
      case RecoveryAction.fallback:
        logD('🔄 Using fallback mode for ${error.operation}');
        if (onFallbackMode != null) {
          onFallbackMode!(error.operation);
          return true;
        }
        break;
        
      case RecoveryAction.reset:
        logD('🔄 Resetting system components');
        if (onSystemReset != null) {
          onSystemReset!();
          return true;
        }
        break;
        
      case RecoveryAction.restart:
        logD('🔄 Restarting navigation system');
        if (onSystemRestart != null) {
          onSystemRestart!();
          return true;
        }
        break;
        
      case RecoveryAction.ignore:
        logD('🤷 Ignoring error for ${error.operation}');
        return true;
        
      case RecoveryAction.escalate:
        return await _escalateError(error);
    }
    
    return false;
  }
  
  Future<bool> _escalateError(NavigationError error) async {
    logD('⬆️ Escalating error: ${error.operation} - ${error.message}');
    
    if (onErrorEscalation != null) {
      onErrorEscalation!(error);
    }
    
    // For critical errors, try one last recovery attempt
    if (error.severity == ErrorSeverity.critical) {
      return await _handleCriticalState();
    }
    
    return false;
  }
  
  RecoveryStrategy _getDefaultStrategy(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return RecoveryStrategy(
          action: RecoveryAction.ignore,
          description: 'Ignore low severity errors',
        );
      case ErrorSeverity.medium:
        return RecoveryStrategy(
          action: RecoveryAction.retry,
          maxRetries: 2,
          description: 'Retry medium severity errors',
        );
      case ErrorSeverity.high:
        return RecoveryStrategy(
          action: RecoveryAction.retry,
          maxRetries: 3,
          delay: Duration(seconds: 2),
          description: 'Retry high severity errors with delay',
        );
      case ErrorSeverity.critical:
        return RecoveryStrategy(
          action: RecoveryAction.escalate,
          description: 'Escalate critical errors immediately',
        );
    }
  }
  
  Map<String, int> _getTopProblematicOperations() {
    final operationCounts = <String, int>{};
    final recentWindow = DateTime.now().subtract(Duration(hours: 1));
    
    for (final error in _errorHistory) {
      if (error.timestamp.isAfter(recentWindow)) {
        operationCounts[error.operation] = (operationCounts[error.operation] ?? 0) + 1;
      }
    }
    
    final sortedOps = operationCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final result = <String, int>{};
    for (int i = 0; i < 5 && i < sortedOps.length; i++) {
      result[sortedOps[i].key] = sortedOps[i].value;
    }
    
    return result;
  }
  
  String _calculateRecoverySuccessRate() {
    if (_lastRecoveryAttempt.isEmpty) return 'N/A';
    
    // This is a simplified calculation - in practice you'd track actual success/failure
    final recentAttempts = _lastRecoveryAttempt.length;
    final estimatedSuccesses = (recentAttempts * 0.8).round(); // Assume 80% success rate
    
    return '${(estimatedSuccesses / recentAttempts * 100).round()}%';
  }
}