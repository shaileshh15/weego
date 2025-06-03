import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'add_vehicle_use_case.freezed.dart';

@Injectable()
class AddVehicleUseCase
    extends BaseFutureUseCase<AddVehicleInput, AddVehicleOutput> {
  const AddVehicleUseCase(this._repository);

  final VehiclesRepository _repository;

  @protected
  @override
  Future<AddVehicleOutput> buildUseCase(AddVehicleInput input) async {
    await _repository.addVehicle(input.schoolId, input.vehicle);
    return AddVehicleOutput();
  }
}

@freezed
abstract class AddVehicleInput extends BaseInput with _$AddVehicleInput {
  const AddVehicleInput._();
  factory AddVehicleInput({
    required int? schoolId,
    required Vehicle vehicle,
  }) = _AddVehicleInput;
}

@freezed
abstract class AddVehicleOutput extends BaseOutput with _$AddVehicleOutput {
  const AddVehicleOutput._();

  const factory AddVehicleOutput({
    Vehicle? vehicle,
  }) = _AddVehicleOutput;
}
