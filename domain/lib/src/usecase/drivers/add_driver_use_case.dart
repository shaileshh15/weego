

import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'add_driver_use_case.freezed.dart';

@Injectable()
class AddDriverUseCase extends BaseFutureUseCase<AddDriverInput, AddDriverOutput> {
  const AddDriverUseCase(this._repository);
  final DriversRepository _repository;

  @protected
  @override
  Future<AddDriverOutput> buildUseCase(AddDriverInput input) async {
    await _repository.addDriver(input.schoolId, input.driver);
    return AddDriverOutput();
  }
}

@freezed
abstract class AddDriverInput extends BaseInput with _$AddDriverInput {
  const AddDriverInput._();
  factory AddDriverInput({
    required int? schoolId,
    required Driver driver,
  }) = _AddDriverInput;
}

@freezed
abstract class AddDriverOutput extends BaseOutput with _$AddDriverOutput {
  const AddDriverOutput._();

  const factory AddDriverOutput({
    Driver? driver,
  }) = _AddDriverOutput;
}
