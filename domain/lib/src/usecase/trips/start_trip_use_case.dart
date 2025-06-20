import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'start_trip_use_case.freezed.dart';

@injectable
class StartTripUseCase extends BaseFutureUseCase<StartTripInput, StartTripOutput> {
  const StartTripUseCase(this._repository);
  final TripsRepository _repository;

  @protected
  @override
  Future<StartTripOutput> buildUseCase(StartTripInput input) async {
    await _repository.startTrip(input.tripId, input.startLocation);
    return StartTripOutput();
  }
}

@freezed
abstract class StartTripInput extends BaseInput with _$StartTripInput {
  const StartTripInput._();
  factory StartTripInput({
    required int tripId,
    required Location startLocation,
  }) = _StartTripInput;
}

@freezed
abstract class StartTripOutput extends BaseOutput with _$StartTripOutput {
  const StartTripOutput._();

  const factory StartTripOutput() = _StartTripOutput;
}
