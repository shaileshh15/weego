
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'is_first_time_launch_use_case.freezed.dart';

@Injectable()
class IsFirstTimeLaunchUseCase extends BaseSyncUseCase<IsFirstTimeLaunchInput, IsFirstTimeLaunchOutput> {
  const IsFirstTimeLaunchUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  IsFirstTimeLaunchOutput buildUseCase(IsFirstTimeLaunchInput input) {
    return IsFirstTimeLaunchOutput(isFirstLaunchApp: _repository.isFirstLaunchApp);
  }
}

@freezed
abstract class IsFirstTimeLaunchInput extends BaseInput with _$IsFirstTimeLaunchInput {
  const IsFirstTimeLaunchInput._();
  const factory IsFirstTimeLaunchInput() = _IsFirstTimeLaunchInput;
}

@freezed
abstract class IsFirstTimeLaunchOutput extends BaseOutput with _$IsFirstTimeLaunchOutput {
  const IsFirstTimeLaunchOutput._();

  const factory IsFirstTimeLaunchOutput({
    @Default(false) bool isFirstLaunchApp,
  }) = _IsFirstTimeLaunchOutput;
}
