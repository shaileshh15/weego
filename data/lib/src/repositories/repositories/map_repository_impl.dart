import 'dart:async';

import 'package:domain/domain.dart';
import '../source/web_socket/websocket_data_source.dart';

class MapRepositoryImpl implements MapRepository {
  final WebSocketDataSource webSocketDataSource;

  MapRepositoryImpl({required this.webSocketDataSource});

  @override
  void closeWebSocket() {
    webSocketDataSource.closeWebSocket();
  }

  @override
  Future<void> openWebSocket(
      Function(Location location) onLocationReceived) async {
    // await webSocketDataSource.connectWebSocket(onLocationReceived);
  }
}
