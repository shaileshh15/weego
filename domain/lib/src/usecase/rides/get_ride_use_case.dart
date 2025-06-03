import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_ride_use_case.freezed.dart';

@Injectable()
class GetRideUseCase extends BaseFutureUseCase<GetRideInput, GetRideOutput> {
  const GetRideUseCase(this._repository);

  final RidesRepository _repository;

  @protected
  @override
  Future<GetRideOutput> buildUseCase(GetRideInput input) async {
    final output = await _repository.getRide(input.rideId);
    return GetRideOutput(ride: output);
  }
}

@freezed
abstract class GetRideInput extends BaseInput with _$GetRideInput {
  const GetRideInput._();
  factory GetRideInput({
    required int rideId,
  }) = _GetRideInput;
}

@freezed
abstract class GetRideOutput extends BaseOutput with _$GetRideOutput {
  const GetRideOutput._();

  const factory GetRideOutput({
    @Default(RideDetail(id: 0)) RideDetail ride,
  }) = _GetRideOutput;
}
