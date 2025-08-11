import 'dart:async';
import 'package:flutter/foundation.dart';

class StateUpdateBatcher {
  Timer? _timer;
  final Duration delay;
  VoidCallback? _pendingUpdate;
  DateTime? _lastUpdateTime;
  int _batchedUpdates = 0;
  
  static const Duration DEFAULT_DELAY = Duration(milliseconds: 100);
  static const Duration MIN_UPDATE_INTERVAL = Duration(milliseconds: 50);
  static const int MAX_BATCHED_UPDATES = 10;
  
  StateUpdateBatcher({this.delay = DEFAULT_DELAY});
  
  void scheduleUpdate(VoidCallback update) {
    _pendingUpdate = update;
    _batchedUpdates++;
    
    // Cancel existing timer
    _timer?.cancel();
    
    // Check if we should force update due to too many batched updates
    if (_shouldForceUpdate()) {
      _executeUpdate();
      return;
    }
    
    // Schedule batched update
    _timer = Timer(delay, _executeUpdate);
  }
  
  void forceUpdate() {
    _timer?.cancel();
    _executeUpdate();
  }
  
  bool _shouldForceUpdate() {
    final now = DateTime.now();
    
    // Force update if too many updates are batched
    if (_batchedUpdates >= MAX_BATCHED_UPDATES) {
      return true;
    }
    
    // Force update if minimum interval has passed since last update
    if (_lastUpdateTime != null && 
        now.difference(_lastUpdateTime!) > MIN_UPDATE_INTERVAL) {
      return true;
    }
    
    return false;
  }
  
  void _executeUpdate() {
    _timer?.cancel();
    
    if (_pendingUpdate != null) {
      _pendingUpdate!();
      _pendingUpdate = null;
      _lastUpdateTime = DateTime.now();
      _batchedUpdates = 0;
    }
  }
  
  void dispose() {
    _timer?.cancel();
    _pendingUpdate = null;
  }
  
  bool get hasPendingUpdate => _pendingUpdate != null;
  
  int get batchedUpdateCount => _batchedUpdates;
  
  Map<String, String> getBatchingStats() {
    return {
      'has_pending_update': hasPendingUpdate.toString(),
      'batched_updates': _batchedUpdates.toString(),
      'last_update': _lastUpdateTime?.toIso8601String() ?? 'never',
      'timer_active': (_timer?.isActive ?? false).toString(),
    };
  }
}

class LocationUpdateBatcher extends StateUpdateBatcher {
  static const Duration LOCATION_BATCH_DELAY = Duration(milliseconds: 200);
  
  LocationUpdateBatcher() : super(delay: LOCATION_BATCH_DELAY);
}

class RouteUpdateBatcher extends StateUpdateBatcher {
  static const Duration ROUTE_BATCH_DELAY = Duration(milliseconds: 300);
  
  RouteUpdateBatcher() : super(delay: ROUTE_BATCH_DELAY);
}