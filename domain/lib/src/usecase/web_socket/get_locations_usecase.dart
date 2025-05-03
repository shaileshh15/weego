import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../entity/rides/location.dart';
import '../../repository/map_repository.dart';

@Injectable()
class WebSocketUseCase {
  final MapRepository repository;

  final StreamController<Location> _locationController =
      StreamController<Location>();
  Stream<Location> get locationStream => _locationController.stream;

  WebSocketUseCase({required this.repository});

  Future<void> openWebSocket(
      Function(Location location) onLocationReceived) async {
    await repository.openWebSocket(onLocationReceived);
  }

  void closeWebSocket() {
    repository.closeWebSocket();
  }

  void dispose() {
    _locationController.close();
  }
}
