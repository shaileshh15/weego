import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_vehicle_use_case.freezed.dart';

@injectable
class GetVehicleUseCase extends BaseFutureUseCase<GetVehicleInput, GetVehicleOutput> {
  const GetVehicleUseCase(this._repository);
  final VehiclesRepository _repository;

  @protected
  @override
  Future<GetVehicleOutput> buildUseCase(GetVehicleInput input) async {
    final vehicle = await _repository.getVehicle(input.vehicleId);
    return GetVehicleOutput(vehicle: vehicle);
  }
}

@freezed
abstract class GetVehicleInput extends BaseInput with _$GetVehicleInput {
  const GetVehicleInput._();
  factory GetVehicleInput({
    required int vehicleId,
  }) = _GetVehicleInput;
}

@freezed
abstract class GetVehicleOutput extends BaseOutput with _$GetVehicleOutput {
  const GetVehicleOutput._();

  const factory GetVehicleOutput({
    @Default(Vehicle()) Vehicle vehicle,
  }) = _GetVehicleOutput;
}