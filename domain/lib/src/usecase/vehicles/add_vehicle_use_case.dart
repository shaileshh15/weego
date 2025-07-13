import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:file_selector/file_selector.dart';

import '../../../domain.dart';

part 'add_vehicle_use_case.freezed.dart';

@injectable
class AddVehicleUseCase
    extends BaseFutureUseCase<AddVehicleInput, AddVehicleOutput> {
  const AddVehicleUseCase(this._repository);

  final VehiclesRepository _repository;

  @protected
  @override
  Future<AddVehicleOutput> buildUseCase(AddVehicleInput input) async {
    final vehicle = await _repository.addVehicle(
      schoolId: input.schoolId,
      vehicle: input.vehicle,
      documents: input.documents,
      onProgress: input.onProgress,
    );
    return AddVehicleOutput(vehicle: vehicle);
  }
}

@freezed
abstract class AddVehicleInput extends BaseInput with _$AddVehicleInput {
  const AddVehicleInput._();
  factory AddVehicleInput({
    required int? schoolId,
    required Vehicle vehicle,
    List<XFile>? documents,
    Function(int, int)? onProgress,
  }) = _AddVehicleInput;
}

@freezed
abstract class AddVehicleOutput extends BaseOutput with _$AddVehicleOutput {
  const AddVehicleOutput._();

  const factory AddVehicleOutput({
    @Default(Vehicle()) Vehicle vehicle,
  }) = _AddVehicleOutput;
}
