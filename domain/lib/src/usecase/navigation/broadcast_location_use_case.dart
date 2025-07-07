import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../repository/navigation_repository.dart';

part 'broadcast_location_use_case.freezed.dart';

@injectable
class BroadcastLocationUseCase extends BaseFutureUseCase<BroadcastLocationInput, BroadcastLocationOutput> {
  const BroadcastLocationUseCase(this._repository);

  final NavigationRepository _repository;

  @protected
  @override
  Future<BroadcastLocationOutput> buildUseCase(BroadcastLocationInput input) async {
    await _repository.broadcastLocation(
      input.tripId,
      input.location,
      input.timestamp,
    );

    return BroadcastLocationOutput(success: true);
  }
}

@freezed
abstract class BroadcastLocationInput extends BaseInput with _$BroadcastLocationInput {
  const BroadcastLocationInput._();
  factory BroadcastLocationInput({
    required int tripId,
    required Location location,
    required DateTime timestamp,
  }) = _BroadcastLocationInput;
}

@freezed
abstract class BroadcastLocationOutput extends BaseOutput with _$BroadcastLocationOutput {
  const BroadcastLocationOutput._();
  factory BroadcastLocationOutput({
    required bool success,
  }) = _BroadcastLocationOutput;
}