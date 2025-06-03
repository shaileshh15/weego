import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'start_tracking_use_case.freezed.dart';

@Injectable()
class StartTrackingUseCase extends BaseFutureUseCase<StartTrackingInput, StartTrackingOutput> {
  const StartTrackingUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Future<StartTrackingOutput> buildUseCase(StartTrackingInput input) async {
    final _ = await _repository.startTracking(input.vehicleId);
    return StartTrackingOutput();
  }
}

@freezed
abstract class StartTrackingInput extends BaseInput with _$StartTrackingInput {
  const StartTrackingInput._();
  factory StartTrackingInput({
    required int vehicleId,
  }) = _StartTrackingInput;
}

@freezed
abstract class StartTrackingOutput extends BaseOutput with _$StartTrackingOutput {
  const StartTrackingOutput._();

  const factory StartTrackingOutput({@Default(false) bool success}) = _StartTrackingOutput;
}
