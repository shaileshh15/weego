import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../repository/vehicle_tracking_repository.dart';

part 'disconnect_websocket_use_case.freezed.dart';

@injectable
class DisconnectWebSocketUseCase extends BaseFutureUseCase<DisconnectWebSocketInput, DisconnectWebSocketOutput> {
  const DisconnectWebSocketUseCase(this._trackingRepository);

  final VehicleTrackingRepository _trackingRepository;

  @protected
  @override
  Future<DisconnectWebSocketOutput> buildUseCase(DisconnectWebSocketInput input) async {
    await _trackingRepository.stopTracking(input.tripId);
    return DisconnectWebSocketOutput();
  }
}

@freezed
abstract class DisconnectWebSocketInput extends BaseInput with _$DisconnectWebSocketInput {
  const DisconnectWebSocketInput._();
  factory DisconnectWebSocketInput({
    required int tripId,
  }) = _DisconnectWebSocketInput;
}

@freezed
abstract class DisconnectWebSocketOutput extends BaseOutput with _$DisconnectWebSocketOutput {
  const DisconnectWebSocketOutput._();
  factory DisconnectWebSocketOutput() = _DisconnectWebSocketOutput;
}
