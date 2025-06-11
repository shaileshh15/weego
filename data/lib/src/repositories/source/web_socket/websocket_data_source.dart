import 'dart:async';
import 'dart:convert';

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
}

@LazySingleton(as: WebSocketDataSource)
class WebSocketDataSourceImpl with LogMixin implements WebSocketDataSource {
  late WebSocketChannel? _channel;
  StreamController<dynamic>? _streamController;
  StreamSubscription<dynamic>? _channelSubscription;
  final AppPreferences _appPreferences;

  WebSocketDataSourceImpl(this._appPreferences);

  @override
  Future<void> closeWebSocket() async {
    // logD("closeWebSocket channel: ready ${ _channel?.ready} isNull :-  ${_channel != null}");
    // Cancel the subscription to the channel stream
    await _channelSubscription?.cancel();
    _channelSubscription = null;
    // Close the stream controller
    await _streamController?.close();
    _streamController = null;

    // Close the WebSocket channel
    if (_channel != null) {
      await _channel?.sink.close();
      _channel = null;
    }

    logD("WebSocket closed successfully");
  }

  @override
  Future<void> connectWebSocket() async {
    final token = _appPreferences.token.replaceAll('Bearer ', '');
    Uri url = Uri.parse(UrlConstants.appApiWebSocketBaseUrl).replace(
      queryParameters: {
        "token": token, // Replace with the actual token
      },
    );
    logD("url $url");
    _channel = WebSocketChannel.connect(url);
    logD(
        "connectWebSocket _channel: ready ${_channel?.ready}  is notNUll: -  ${_channel != null}");
    // Create a broadcast stream controller to allow multiple listeners
    _streamController = StreamController<dynamic>.broadcast();
    // Subscribe to the channel stream and forward messages to our controller
    _channelSubscription = _channel!.stream.listen(
          (data) {
        if (_streamController?.isClosed == false) {
          _streamController?.add(data);
        }
      },
      onError: (error) {
        logE("WebSocket error: $error");
        if (_streamController?.isClosed == false) {
          _streamController?.addError(error);
        }
      },
      onDone: () {
        logD("WebSocket connection closed");
        closeWebSocket();
      },
    );
    logD("WebSocket connection established");
  }

  // function to subscribe the channel on the websocket
  @override
  Future<void> subscribeChannel(int tripId) async {

    if (_channel != null) {
      await _channel!.ready;
      logD("Subscribing to channel for vehicle ID: $tripId");
      final msg = {
        'command': 'subscribe',
        'identifier':
        json.encode({'channel': 'TripLocationUpdateChannel', 'trip_id': tripId})
      };
      logD("Subcribing ${json.encode(msg)} ");
      _channel?.sink.add(json.encode(msg));
    } else {
      logD("WebSocket channel is not connected.");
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
  Future<void> sendMessage(String message) async {
    if (_channel == null) {
      logE("Cannot send message: WebSocket is not connected");
      throw Exception("WebSocket is not connected");
    }

    try {
      _channel!.sink.add(message);
      logD("Message sent to WebSocket: $message");
      return Future.value();
    } catch (e) {
      logE("Error sending message to WebSocket: $e");
      throw Exception("Failed to send message: $e");
    }
  }
}
