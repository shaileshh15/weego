import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../entity/navigation/trip_navigation_state.dart';
import '../../repository/navigation_repository.dart';
import '../../repository/vehicle_tracking_repository.dart';
import 'disconnect_websocket_use_case.dart';

part 'navigation_stream_use_cases.freezed.dart';

@injectable
class ConnectWebSocketUseCase extends BaseFutureUseCase<ConnectWebSocketInput, ConnectWebSocketOutput> {
  const ConnectWebSocketUseCase(this._trackingRepository);

  final VehicleTrackingRepository _trackingRepository;

  @protected
  @override
  Future<ConnectWebSocketOutput> buildUseCase(ConnectWebSocketInput input) async {
    await _trackingRepository.startTracking(input.tripId);
    return ConnectWebSocketOutput();
  }
}

@freezed
abstract class ConnectWebSocketInput extends BaseInput with _$ConnectWebSocketInput {
  const ConnectWebSocketInput._();
  factory ConnectWebSocketInput({
    required int tripId,
  }) = _ConnectWebSocketInput;
}

@freezed
abstract class ConnectWebSocketOutput extends BaseOutput with _$ConnectWebSocketOutput {
  const ConnectWebSocketOutput._();
  factory ConnectWebSocketOutput() = _ConnectWebSocketOutput;
}

@injectable
class GetNavigationStateStreamUseCase extends BaseStreamUseCase<GetNavigationStateStreamInput, TripNavigationState> {
  const GetNavigationStateStreamUseCase(this._repository);

  final NavigationRepository _repository;

  @protected
  @override
  Stream<TripNavigationState> buildUseCase(GetNavigationStateStreamInput input) {
    return _repository.getNavigationStateStream(input.tripId);
  }
}

@freezed
abstract class GetNavigationStateStreamInput extends BaseInput with _$GetNavigationStateStreamInput {
  const GetNavigationStateStreamInput._();
  factory GetNavigationStateStreamInput({
    required int tripId,
  }) = _GetNavigationStateStreamInput;
}
//
// @injectable
// class DisconnectWebSocketUseCase extends BaseFutureUseCase<DisconnectWebSocketInput, DisconnectWebSocketOutput> {
//   const DisconnectWebSocketUseCase(this._trackingRepository);
//
//   final VehicleTrackingRepository _trackingRepository;
//
//   @protected
//   @override
//   Future<DisconnectWebSocketOutput> buildUseCase(DisconnectWebSocketInput input) async {
//     await _trackingRepository.stopTracking(input.tripId);
//     return DisconnectWebSocketOutput();
//   }
// }
//
// @freezed
// abstract class DisconnectWebSocketInput extends BaseInput with _$DisconnectWebSocketInput {
//   const DisconnectWebSocketInput._();
//   factory DisconnectWebSocketInput({
//     required int tripId,
//   }) = _DisconnectWebSocketInput;
// }
//
// @freezed
// abstract class DisconnectWebSocketOutput extends BaseOutput with _$DisconnectWebSocketOutput {
//   const DisconnectWebSocketOutput._();
//   factory DisconnectWebSocketOutput() = _DisconnectWebSocketOutput;
// }
