import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../../domain.dart';

part 'register_use_case.freezed.dart';

@injectable
class RegisterUseCase
    extends BaseFutureUseCase<RegistrationInput, RegistrationOutput> {
  const RegisterUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<RegistrationOutput> buildUseCase(RegistrationInput input) async {
    if (input.name.isEmpty) {
      throw const ValidationException(ValidationExceptionKind.emptyName);
    }
    if (input.email.isEmpty) {
      throw const ValidationException(ValidationExceptionKind.emptyEmail);
    }
    if (!ValidationUtils.isValidEmail(input.email)) {
      throw const ValidationException(ValidationExceptionKind.invalidEmail);
    }
    if (input.password.isEmpty) {
      throw const ValidationException(ValidationExceptionKind.emptyPassword);
    }
    if (!ValidationUtils.isValidPassword(input.password)) {
      throw const ValidationException(ValidationExceptionKind.invalidPassword);
    }
    // if (input.phoneNumber.isEmpty) {
    //   throw const ValidationException(ValidationExceptionKind.invalidPhoneNumber);
    // }
    // await _repository.register(
    //     name: input.name, email: input.email, password: input.password);

    return const RegistrationOutput();
  }
}

@freezed
abstract class RegistrationInput extends BaseInput with _$RegistrationInput {
  const RegistrationInput._();
  const factory RegistrationInput({
    required String name,
    required String email,
    required String password,
  }) = _RegistrationInput;
}

@freezed
abstract class RegistrationOutput extends BaseOutput with _$RegistrationOutput {
  const RegistrationOutput._();

  const factory RegistrationOutput(
      //{ @Default(("", null)) OTPVerification verificationInfo }
      ) = _RegistrationOutput;
}
