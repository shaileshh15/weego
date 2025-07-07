import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter/cupertino.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

abstract class WebSocketDataSource {
  Future<void> connectWebSocket();

  Future<void> closeWebSocket();

  Future<void> subscribeChannel(int tripId);

  Future<void> unSubscribeChannel(int tripId);

  Stream<dynamic> get stream;

  Future<void> sendMessage(String message);
  
  bool get isConnected;
  
  String get connectionStatus;
}

@LazySingleton(as: WebSocketDataSource)
class WebSocketDataSourceImpl with LogMixin implements WebSocketDataSource {
  WebSocketChannel? _channel;
  StreamController<dynamic>? _streamController;
  StreamSubscription<dynamic>? _channelSubscription;
  final AppPreferences _appPreferences;

  WebSocketDataSourceImpl(this._appPreferences);

  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      logE("Max reconnection attempts reached. Giving up.");
      return;
    }
    
    // Don't schedule if already scheduled
    if (_reconnectTimer != null && _reconnectTimer!.isActive) {
      logD("Reconnection already scheduled, skipping");
      return;
    }
    
    _reconnectAttempts++;
    final delay = Duration(seconds: math.min(30, math.pow(2, _reconnectAttempts).toInt()));
    
    logD("Scheduling WebSocket reconnection in ${delay.inSeconds} seconds (attempt $_reconnectAttempts)");
    
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () async {
      try {
        logD("Attempting WebSocket reconnection (attempt $_reconnectAttempts)");
        await connectWebSocket();
        _reconnectAttempts = 0; // Reset on successful connection
        logD("WebSocket reconnection successful");
      } catch (e) {
        logE("Reconnection attempt $_reconnectAttempts failed: $e");
        // Don't immediately schedule again, let the error handler in connectWebSocket handle it
      }
    });
  }

  @override
  Future<void> closeWebSocket() async {
    logD("Closing WebSocket connection...");
    
    // Cancel reconnection timer
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    
    // Cancel the subscription to the channel stream
    await _channelSubscription?.cancel();
    _channelSubscription = null;
    
    // Close the stream controller
    await _streamController?.close();
    _streamController = null;

    // Close the WebSocket channel
    if (_channel != null) {
      try {
        await _channel!.sink.close();
      } catch (e) {
        logE("Error closing WebSocket sink: $e");
      }
      _channel = null;
    }

    logD("WebSocket closed successfully");
  }

  @override
  Future<void> connectWebSocket() async {
    try {
      // Close existing connection if any
      if (_channel != null) {
        logD("Closing existing WebSocket connection");
        await closeWebSocket();
      }

      final token = _appPreferences.token?.replaceAll('Bearer ', '') ?? '';
      if (token.isEmpty) {
        throw Exception('Authentication token is empty or null');
      }

      Uri url = Uri.parse(UrlConstants.appApiWebSocketBaseUrl).replace(
        queryParameters: {
          "token": token,
        },
      );
      logD("Connecting to WebSocket: $url");
      
      _channel = WebSocketChannel.connect(url);
      
      if (_channel == null) {
        throw Exception('Failed to create WebSocket channel');
      }
      
      // Wait for connection to be ready with timeout
      await _channel!.ready.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          logE('WebSocket connection timeout after 10 seconds');
          throw Exception('WebSocket connection timeout');
        },
      );
      
      logD("WebSocket connection ready");
      
      // Create a broadcast stream controller to allow multiple listeners
      _streamController = StreamController<dynamic>.broadcast();
      
      // Subscribe to the channel stream and forward messages to our controller
      _channelSubscription = _channel!.stream.listen(
        (data) {
          logD("WebSocket received: $data");
          if (_streamController?.isClosed == false) {
            _streamController?.add(data);
          }
        },
        onError: (error) {
          logE("WebSocket error: $error");
          if (_streamController?.isClosed == false) {
            _streamController?.addError(error);
          }
          // Only attempt to reconnect if channel still exists and not manually closed
          if (_channel != null && _reconnectAttempts < _maxReconnectAttempts) {
            _scheduleReconnect();
          }
        },
        onDone: () {
          logD("WebSocket connection closed");
          // Only attempt to reconnect if channel still exists and not manually closed
          if (_channel != null && _reconnectAttempts < _maxReconnectAttempts) {
            _scheduleReconnect();
          }
        },
      );
      
      logD("✅ WebSocket connection established successfully");
    } catch (e) {
      logE("❌ Failed to connect WebSocket: $e");
      
      // Clean up on connection failure
      _channel = null;
      await _streamController?.close();
      _streamController = null;
      await _channelSubscription?.cancel();
      _channelSubscription = null;
      
      throw Exception('WebSocket connection failed: $e');
    }
  }

  // function to subscribe the channel on the websocket
  @override
  Future<void> subscribeChannel(int tripId) async {
    if (_channel == null) {
      logE("WebSocket channel is not connected. Cannot subscribe to channel.");
      throw Exception('WebSocket not connected');
    }

    try {
      await _channel!.ready;
      logD("Subscribing to channel for trip ID: $tripId");
      
      final msg = {
        'command': 'subscribe',
        'identifier': json.encode({
          'channel': 'TripLocationUpdateChannel', 
          'trip_id': tripId
        })
      };
      
      final msgString = json.encode(msg);
      logD("Subscribing with message: $msgString");
      
      _channel!.sink.add(msgString);
      
      // Wait a bit for subscription confirmation
      await Future.delayed(const Duration(milliseconds: 500));
      logD("Successfully subscribed to channel for trip ID: $tripId");
    } catch (e) {
      logE("Failed to subscribe to channel: $e");
      throw Exception('Channel subscription failed: $e');
    }
  }

  // function to unsubscribe the channel on the websocket
  @override
  Future<void> unSubscribeChannel(int tripId) async {
    if (_channel != null) {
      await _channel?.ready;
      logD("UnSubscribing to channel for Trip ID: $tripId");
      final msg = {
        'command': 'unsubscribe',
        'identifier':
        json.encode({'channel': 'TripLocationUpdateChannel', 'trip_id': tripId})
      };
      _channel?.sink.add(json.encode(msg));
    } else {
      logD("WebSocket channel is not connected.");
    }
  }

  // function return the Stream of the websocket
  @override
  Stream<dynamic> get stream {
    if (_streamController != null) {
      return _streamController!.stream;
    } else {
      throw Exception('WebSocket channel is not connected.');
    }
  }

  @override
  bool get isConnected => _channel != null;
  
  @override
  String get connectionStatus {
    if (_channel == null) return 'Disconnected';
    if (_reconnectTimer?.isActive == true) return 'Reconnecting (attempt $_reconnectAttempts)';
    return 'Connected';
  }
  
  @override
  Future<void> sendMessage(String message) async {
    if (_channel == null) {
      logE("Cannot send message: WebSocket is not connected");
      throw Exception("WebSocket is not connected");
    }

    try {
      // Check if channel is still open
      await _channel!.ready;
      _channel!.sink.add(message);
      logD("✅ Message sent to WebSocket: $message");
      return Future.value();
    } catch (e) {
      logE("❌ Error sending message to WebSocket: $e");
      // Try to reconnect if sending fails
      if (_reconnectAttempts < _maxReconnectAttempts) {
        _scheduleReconnect();
      }
      throw Exception("Failed to send message: $e");
    }
  }
}
