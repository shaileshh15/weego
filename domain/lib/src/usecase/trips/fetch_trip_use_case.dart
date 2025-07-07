import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'fetch_trip_use_case.freezed.dart';

@injectable
class FetchTripUseCase extends BaseFutureUseCase<FetchTripInput, FetchTripOutput> {
  const FetchTripUseCase(this._repository);

  final TripsRepository _repository;

  @protected
  @override
  Future<FetchTripOutput> buildUseCase(FetchTripInput input) async {
    final trip = await _repository.getRide(input.tripId);
    return FetchTripOutput(trip: trip);
  }
}

@freezed
abstract class FetchTripInput extends BaseInput with _$FetchTripInput {
  const FetchTripInput._();

  factory FetchTripInput({
    required int tripId,
  }) = _FetchTripInput;
}

@freezed
abstract class FetchTripOutput extends BaseOutput with _$FetchTripOutput {
  const FetchTripOutput._();

  const factory FetchTripOutput({
    required RideDetail trip,
  }) = _FetchTripOutput;
}
