import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../entity/navigation/trip_navigation_state.dart';
import '../../repository/navigation_repository.dart';
import 'navigation_stream_use_cases.dart';

part 'start_navigation_use_case.freezed.dart';

@injectable
class StartNavigationUseCase extends BaseFutureUseCase<StartNavigationInput, StartNavigationOutput> {
  const StartNavigationUseCase(this._repository, this._trackingUseCase, this._webSocketUseCase);

  final NavigationRepository _repository;
  final StartTrackingUseCase _trackingUseCase;
  final ConnectWebSocketUseCase _webSocketUseCase;

  @protected
  @override
  Future<StartNavigationOutput> buildUseCase(StartNavigationInput input) async {
    // Start location tracking
    await _trackingUseCase.execute(StartTrackingInput(vehicleId: input.tripId));

    // Connect to WebSocket for real-time updates
    await _webSocketUseCase.execute(ConnectWebSocketInput(tripId: input.tripId));

    // Start navigation
    final navigationState = await _repository.startNavigation(input.tripId);

    return StartNavigationOutput(navigationState: navigationState);
  }
}

@freezed
abstract class StartNavigationInput extends BaseInput with _$StartNavigationInput {
  const StartNavigationInput._();
  factory StartNavigationInput({
    required int tripId,
  }) = _StartNavigationInput;
}

@freezed
abstract class StartNavigationOutput extends BaseOutput with _$StartNavigationOutput {
  const StartNavigationOutput._();
  factory StartNavigationOutput({
    required TripNavigationState navigationState,
  }) = _StartNavigationOutput;
}
