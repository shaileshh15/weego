
import 'package:domain/domain.dart';
import 'package:domain/src/repository/Drivers_repository.dart' hide DriversRepository;
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'delete_driver_use_case.freezed.dart';

@injectable
class DeleteDriverUseCase extends BaseFutureUseCase<DeleteDriverInput, DeleteDriverOutput> {
  const DeleteDriverUseCase(this._repository);
  final DriversRepository _repository;

  @protected
  @override
  Future<DeleteDriverOutput> buildUseCase(DeleteDriverInput input) async {
    await _repository.deleteDriver(input.driverId);
    return DeleteDriverOutput();
  }
}

@freezed
abstract class DeleteDriverInput extends BaseInput with _$DeleteDriverInput {
  const DeleteDriverInput._();
  factory DeleteDriverInput({
    required int? schoolId,
    required int driverId,
  }) = _DeleteDriverInput;
}

@freezed
abstract class DeleteDriverOutput extends BaseOutput with _$DeleteDriverOutput {
  const DeleteDriverOutput._();

  const factory DeleteDriverOutput({
    Driver? driver,
  }) = _DeleteDriverOutput;
}
