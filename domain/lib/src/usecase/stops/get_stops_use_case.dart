import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';


part 'get_stops_use_case.freezed.dart';

@Injectable()
class GetStopsUseCase extends BaseFutureUseCase<GetStopsInput, GetStopsOutput> {
  const GetStopsUseCase(this._repository);

  final RidesRepository _repository;

  @protected
  @override
  Future<GetStopsOutput> buildUseCase(GetStopsInput input) async {
    final output = await _repository.getRide(input.rideId);
    return GetStopsOutput(rideDetail: output);
  }
}

@freezed
abstract class GetStopsInput extends BaseInput with _$GetStopsInput {
  const GetStopsInput._();
  factory GetStopsInput({
    required int rideId,
  }) = _GetStopsInput;
}

@freezed
abstract class GetStopsOutput extends BaseOutput with _$GetStopsOutput {
  const GetStopsOutput._();

  const factory GetStopsOutput({
    @Default(RideDetail()) RideDetail rideDetail,
  }) = _GetStopsOutput;
}
