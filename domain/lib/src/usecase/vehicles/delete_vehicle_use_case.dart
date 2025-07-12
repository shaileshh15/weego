import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'delete_vehicle_use_case.freezed.dart';

@injectable
class DeleteVehicleUseCase extends BaseFutureUseCase<DeleteVehicleInput, DeleteVehicleOutput> {
  const DeleteVehicleUseCase(this._repository);
  final VehiclesRepository _repository;

  @protected
  @override
  Future<DeleteVehicleOutput> buildUseCase(DeleteVehicleInput input) async {
    await _repository.deleteVehicle(input.vehicleId);
    return const DeleteVehicleOutput(success: true);
  }
}

@freezed
abstract class DeleteVehicleInput extends BaseInput with _$DeleteVehicleInput {
  const DeleteVehicleInput._();
  factory DeleteVehicleInput({
    required int vehicleId,
  }) = _DeleteVehicleInput;
}

@freezed
abstract class DeleteVehicleOutput extends BaseOutput with _$DeleteVehicleOutput {
  const DeleteVehicleOutput._();

  const factory DeleteVehicleOutput({
    @Default(false) bool success,
  }) = _DeleteVehicleOutput;
}