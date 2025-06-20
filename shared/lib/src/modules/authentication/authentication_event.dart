part of 'authentication_bloc.dart';

@freezed
sealed class AuthenticationEvent with _$AuthenticationEvent {
  const factory AuthenticationEvent.started(AuthenticationMedium medium) = _Started;
  const factory AuthenticationEvent.emailAddressChanged({
    required String emailAddress,
  }) = _EmailChanged;
  const factory AuthenticationEvent.phoneNumberChanged({
    required PhoneNumber phoneNumber,
  }) = _UserPhoneNumberChanged;
  const factory AuthenticationEvent.passwordChanged({
    required String password,
  }) = _PasswordChanged;
  const factory AuthenticationEvent.obscureTextChanged() = _ObscureTextChanged;
  const factory AuthenticationEvent.signInButtonPressed() = _SigninButtonPressed;
  const factory AuthenticationEvent.forgotPasswordButtonPressed() = _ForgotPasswordButtonPressed;
  const factory AuthenticationEvent.changeAuthenticationMediumButtonPressed() = _ChangeAuthenticationMediumButtonPressed;
  const factory AuthenticationEvent.navigated() = _Navigated;
}
