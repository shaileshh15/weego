import '../entity/rides/location.dart';

abstract class MapRepository {
  Future<void> openWebSocket(Function(Location location) onLocationReceived);

  void closeWebSocket();
}
