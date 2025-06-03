import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../domain.dart';

part 'reset_password_use_case.freezed.dart';

@Injectable()
class ResetPasswordUseCase
    extends BaseFutureUseCase<ResetPasswordInput, ResetPasswordOutput> {
  const ResetPasswordUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<ResetPasswordOutput> buildUseCase(ResetPasswordInput input) async {
    if (input.password.isEmpty) {
      throw const ValidationException(ValidationExceptionKind.emptyPassword);
    }
    if (!ValidationUtils.isValidPassword(input.password)) {
      throw const ValidationException(ValidationExceptionKind.invalidPassword);
    }

    await _repository.reset_password(input.password);

    return const ResetPasswordOutput();
  }
}

@freezed
abstract class ResetPasswordInput extends BaseInput with _$ResetPasswordInput {
  const ResetPasswordInput._();
  const factory ResetPasswordInput({
    required String password,
  }) = _ResetPasswordInput;
}

@freezed
abstract class ResetPasswordOutput extends BaseOutput with _$ResetPasswordOutput {
  const ResetPasswordOutput._();

  const factory ResetPasswordOutput() = _ResetPasswordput;
}
