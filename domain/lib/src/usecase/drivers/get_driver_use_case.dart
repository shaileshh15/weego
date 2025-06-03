import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_driver_use_case.freezed.dart';

@Injectable()
class GetDriverUseCase
    extends BaseFutureUseCase<GetDriverInput, GetDriverOutput> {
  const GetDriverUseCase(this._repository);

  final DriversRepository _repository;

  @protected
  @override
  Future<GetDriverOutput> buildUseCase(GetDriverInput input) async {
    final output = await _repository.getDriver(input.driverId);
    return GetDriverOutput(driver: output);
  }
}

@freezed
abstract class GetDriverInput extends BaseInput with _$GetDriverInput {
  const GetDriverInput._();
  factory GetDriverInput({
    required int driverId,
  }) = _GetDriverInput;
}

@freezed
abstract class GetDriverOutput extends BaseOutput with _$GetDriverOutput {
  const GetDriverOutput._();

  const factory GetDriverOutput({
    @Default(Driver()) Driver driver,
  }) = _GetDriverOutput;
}
