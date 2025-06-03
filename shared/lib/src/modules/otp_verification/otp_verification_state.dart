part of 'otp_verification_bloc.dart';

@freezed
sealed class OtpVerificationState with _$OtpVerificationState {
  const factory OtpVerificationState.initial({
    @Default(60) int remainingSeconds,
    @Default('') String currentOtp,
  }) = OtpVerificationInitialState;

  const factory OtpVerificationState.loading({required String currentOtp}) =
      OtpVerificationLoadingState;

  const factory OtpVerificationState.success() = OtpVerificationSuccessState;

  const factory OtpVerificationState.error(
    String message, {
    @Default(60) int remainingSeconds,
    required String currentOtp,
  }) = OtpVerificationErrorState;
}
