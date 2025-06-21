
import 'package:domain/domain.dart';
import 'package:domain/src/repository/Drivers_repository.dart' hide DriversRepository;
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'update_driver_use_case.freezed.dart';

@injectable
class UpdateDriverUseCase extends BaseFutureUseCase<UpdateDriverInput, UpdateDriverOutput> {
  const UpdateDriverUseCase(this._repository);
  final DriversRepository _repository;

  @protected
  @override
  Future<UpdateDriverOutput> buildUseCase(UpdateDriverInput input) async {
    await _repository.updateDriver(input.schoolId, input.driver);
    return UpdateDriverOutput();
  }
}

@freezed
abstract class UpdateDriverInput extends BaseInput with _$UpdateDriverInput {
  const UpdateDriverInput._();
  factory UpdateDriverInput({
    required int? schoolId,
    required Driver driver,
  }) = _UpdateDriverInput;
}

@freezed
abstract class UpdateDriverOutput extends BaseOutput with _$UpdateDriverOutput {
  const UpdateDriverOutput._();

  const factory UpdateDriverOutput({
    Driver? driver,
  }) = _UpdateDriverOutput;
}
