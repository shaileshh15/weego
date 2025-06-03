import 'package:domain/src/core/dartz_x.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../domain.dart';

part 'login_use_case.freezed.dart';

@Injectable()
class LoginUseCase extends BaseFutureUseCase<LoginInput, LoginOutput> {
  const LoginUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<LoginOutput> buildUseCase(LoginInput input) async {
    // if (!(ValidationUtils.isValidEmail(input.emailOrPhone) ||
    //     ValidationUtils.isValidEmail(input.emailOrPhone))) {
    //   throw const ValidationException(
    //       ValidationExceptionKind.invalidEmailOrPhone);
    // }
    // if (!(ValidationUtils.isValidPassword(input.password) ||
    //     ValidationUtils.isValidPassword(input.password))) {
    //   throw const ValidationException(
    //       ValidationExceptionKind.invalidPassword);
    // }
    switch (input.medium) {
      case AuthenticationMedium.email:
        await _repository.loginWithEmailAddress(
            input.emailOrPhone.emailAddress.value.asRight());
        break;
      case AuthenticationMedium.phone:
        await _repository.loginWithPhoneNumber(
            input.emailOrPhone.phoneNumber.value.asRight());
        break;
      case AuthenticationMedium.emailAndPassword:
        await _repository.loginWithEmailAndPassword(
            input.emailOrPhone.emailAddress.value.asRight(),
            input.emailOrPhone.password.value.asRight());
    }
    return const LoginOutput();
  }
}

@freezed
abstract class LoginInput extends BaseInput with _$LoginInput {
  const LoginInput._();
  const factory LoginInput({
    required Credentials emailOrPhone,
    required AuthenticationMedium medium,
  }) = _LoginInput;
}

@freezed
abstract class LoginOutput extends BaseOutput with _$LoginOutput {
  const LoginOutput._();

  const factory LoginOutput() = _LoginOutput;
}
