import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../domain.dart';

part 'verification_code_use_case.freezed.dart';

@Injectable()
class VerificationCodeUseCase
    extends BaseFutureUseCase<VerificationCodeInput, VerificationCodeOutput> {
  const VerificationCodeUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<VerificationCodeOutput> buildUseCase(
      VerificationCodeInput input) async {
    // if (!ValidationUtils.isValidVerificationCode(
    //     input.vcode, input.vcodeLength)) {
    //   throw const ValidationException(
    //       ValidationExceptionKind.invalidVerificationCode);
    // }

    await _repository.verificationCode(input.phoneNumber, input.otpCode);

    return const VerificationCodeOutput();
  }
}

@freezed
abstract class VerificationCodeInput extends BaseInput with _$VerificationCodeInput {
  const VerificationCodeInput._();
  const factory VerificationCodeInput({
    required String phoneNumber,
    required String otpCode,
  }) = _VerificationCodeInput;
}

@freezed
abstract class VerificationCodeOutput extends BaseOutput with _$VerificationCodeOutput {
  const VerificationCodeOutput._();

  const factory VerificationCodeOutput() = _VerificationCodeOutput;
}
