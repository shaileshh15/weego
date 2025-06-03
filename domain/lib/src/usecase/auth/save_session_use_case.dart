



import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'save_session_use_case.freezed.dart';

@Injectable()
class SaveSessionUseCase
    extends BaseFutureUseCase<SaveSessionUseCaseInput, SaveSessionUseCaseOutput> {
  const SaveSessionUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<SaveSessionUseCaseOutput> buildUseCase(SaveSessionUseCaseInput input) async {
    return SaveSessionUseCaseOutput(tokenSaved: await _repository.saveIdToken(input.idToken ?? ""));
  }
}

@freezed
abstract class SaveSessionUseCaseInput extends BaseInput with _$SaveSessionUseCaseInput {
  const SaveSessionUseCaseInput._();
  const factory SaveSessionUseCaseInput(
      String? idToken,
      ) = _SaveSessionUseCaseInput;
}

@freezed
abstract class SaveSessionUseCaseOutput extends BaseOutput with _$SaveSessionUseCaseOutput {
  const SaveSessionUseCaseOutput._();

  const factory SaveSessionUseCaseOutput({
    @Default(false) bool tokenSaved,
  }) = _SaveSessionUseCaseOutput;
}
