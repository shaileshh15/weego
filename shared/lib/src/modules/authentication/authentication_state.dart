part of 'authentication_bloc.dart';

@freezed
sealed class AuthenticationState with _$AuthenticationState {
  const factory AuthenticationState(
      {required bool isSubmitting,
      required bool hidePassword,
      required bool showValidationError,
      required Credentials credentials,
      required Option<Either<AuthFailure, Unit>> failureOrSuccessOption,
      String? errorMessage,
      @Default(AuthenticationMedium.phone)
      AuthenticationMedium authenticationMedium,
      @Default(false) bool isValid,
      bool? successfulAuthenticated}) = _AuthenticationState;

  factory AuthenticationState.initial() {
    return AuthenticationState(
        isSubmitting: false,
        hidePassword: true,
        showValidationError: false,
        credentials: Credentials.empty(),
        failureOrSuccessOption: none(),
        errorMessage: null,
        authenticationMedium: AuthenticationMedium.phone,
        isValid: false,
        successfulAuthenticated: false);
  }
}

enum AuthenticationMedium {
  email,
  phone,
  emailAndPassword,
}
