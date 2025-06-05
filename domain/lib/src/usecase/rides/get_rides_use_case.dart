
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_rides_use_case.freezed.dart';

@Injectable()
class GetRidesUseCase extends BaseFutureUseCase<GetRidesInput, GetRidesOutput> {
  const GetRidesUseCase(this._repository);
  final RidesRepository _repository;

  @protected
  @override
  Future<GetRidesOutput> buildUseCase(GetRidesInput input) async {
    final output = await _repository.fetchRides(input.schoolId, input.status, input.routeId, input.vehicleId, input.page, input.perPage);
    return GetRidesOutput(rides: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetRidesInput extends BaseInput with _$GetRidesInput {
  const GetRidesInput._();
  factory GetRidesInput({
    required int? schoolId,
    Status? status,
    int? routeId,
    int? vehicleId,
    required int page,
    required int perPage,
  }) = _GetRidesInput;
}

@freezed
abstract class GetRidesOutput extends BaseOutput with _$GetRidesOutput {
  const GetRidesOutput._();

  const factory GetRidesOutput({
    @Default([]) List<Ride> rides,
    String? nextPageToken,
  }) = _GetRidesOutput;
}
