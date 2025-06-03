

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'stop_tracking_use_case.freezed.dart';

@Injectable()
class StopTrackingUseCase extends BaseFutureUseCase<StopTrackingInput, StopTrackingOutput> {
  const StopTrackingUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Future<StopTrackingOutput> buildUseCase(StopTrackingInput input) async {
    final _ = await _repository.stopTracking(input.tripId);
    return StopTrackingOutput();
  }
}

@freezed
abstract class StopTrackingInput extends BaseInput with _$StopTrackingInput {
  const StopTrackingInput._();
  factory StopTrackingInput({
    required int tripId,
  }) = _StopTrackingInput;
}

@freezed
abstract class StopTrackingOutput extends BaseOutput with _$StopTrackingOutput {
  const StopTrackingOutput._();

  const factory StopTrackingOutput() = _StopTrackingOutput;
}
