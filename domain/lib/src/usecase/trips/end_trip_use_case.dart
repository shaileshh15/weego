import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'end_trip_use_case.freezed.dart';

@injectable
class EndTripUseCase extends BaseFutureUseCase<EndTripInput, EndTripOutput> {
  const EndTripUseCase(this._repository);
  final TripsRepository _repository;

  @protected
  @override
  Future<EndTripOutput> buildUseCase(EndTripInput input) async {
    await _repository.endTrip(input.tripId, input.endLocation);
    return EndTripOutput();
  }
}

@freezed
abstract class EndTripInput extends BaseInput with _$EndTripInput {
  const EndTripInput._();
  factory EndTripInput({
    required int tripId,
    required Location endLocation,
  }) = _EndTripInput;
}

@freezed
abstract class EndTripOutput extends BaseOutput with _$EndTripOutput {
  const EndTripOutput._();

  const factory EndTripOutput() = _EndTripOutput;
}
