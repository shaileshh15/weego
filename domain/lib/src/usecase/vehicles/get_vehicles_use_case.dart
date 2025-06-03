import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_vehicles_use_case.freezed.dart';

@Injectable()
class GetVehiclesUseCase extends BaseFutureUseCase<GetVehiclesInput, GetVehiclesOutput> {
  const GetVehiclesUseCase(this._repository);
  final VehiclesRepository _repository;

  @protected
  @override
  Future<GetVehiclesOutput> buildUseCase(GetVehiclesInput input) async {
    final output = await _repository.fetchVehicles(input.schoolId, input.search, input.withoutRoute, input.withDriverAttendee, input.page, input.perPage);
    return GetVehiclesOutput(vehicles: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetVehiclesInput extends BaseInput with _$GetVehiclesInput {
  const GetVehiclesInput._();
  factory GetVehiclesInput({
    required int? schoolId,
    required String? search,
    required bool withoutRoute,
    required bool withDriverAttendee,
    required int page,
    required int perPage,
  }) = _GetVehiclesInput;
}

@freezed
abstract class GetVehiclesOutput extends BaseOutput with _$GetVehiclesOutput {
  const GetVehiclesOutput._();

  const factory GetVehiclesOutput({
    @Default([]) List<Vehicle> vehicles,
    String? nextPageToken,
  }) = _GetVehiclesOutput;
}
