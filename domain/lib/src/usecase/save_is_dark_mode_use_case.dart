import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../domain.dart';

part 'save_is_dark_mode_use_case.freezed.dart';

@Injectable()
class SaveIsDarkModeUseCase extends BaseFutureUseCase<SaveIsDarkModeInput, SaveIsDarkModeOutput> {
  SaveIsDarkModeUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<SaveIsDarkModeOutput> buildUseCase(SaveIsDarkModeInput input) async {
    await _repository.saveIsDarkMode(input.themeMode);

    return const SaveIsDarkModeOutput();
  }
}

@freezed
abstract class SaveIsDarkModeInput extends BaseInput with _$SaveIsDarkModeInput {
  const SaveIsDarkModeInput._();
  const factory SaveIsDarkModeInput({
    required AppThemeType themeMode,
  }) = _SaveIsDarkModeInput;
}

@freezed
abstract class SaveIsDarkModeOutput extends BaseOutput with _$SaveIsDarkModeOutput {
  const SaveIsDarkModeOutput._();

  const factory SaveIsDarkModeOutput() = _SaveIsDarkModeOutput;
}
