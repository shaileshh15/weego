part of 'otp_verification_bloc.dart';

@freezed
sealed class OtpVerificationEvent with _$OtpVerificationEvent {
  const factory OtpVerificationEvent.started(String phoneNumber) = _Started;

  const factory OtpVerificationEvent.submit(String otpCode) =
      SubmitOtpVerificationEvent;

  const factory OtpVerificationEvent.resend() = ResendOtpVerificationEvent;

  const factory OtpVerificationEvent.updateTimer(int remainingSeconds) =
      UpdateTimerEvent;
  const factory OtpVerificationEvent.onOtpChanged({
    required String otp,
  }) = _OnOtpChanged;
}
