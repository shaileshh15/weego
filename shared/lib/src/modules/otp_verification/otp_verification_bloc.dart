import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'otp_verification_event.dart';

part 'otp_verification_state.dart';

part 'otp_verification_bloc.freezed.dart';

@Injectable()
class OtpVerificationBloc
    extends Bloc<OtpVerificationEvent, OtpVerificationState> with LogMixin {
  OtpVerificationBloc(this._verificationCodeUseCase)
      : super(const OtpVerificationState.initial()) {
    _exceptionMessageMapper = ExceptionMessageMapper();
    on<SubmitOtpVerificationEvent>(_onSubmitOtp);
    on<ResendOtpVerificationEvent>(_onResendOtp);
    on<_OnOtpChanged>(_onOtpChanged);
    on<UpdateTimerEvent>(_onUpdateTimer);
    on<_Started>(_onStarted);
    _startTimer();
  }

  String _phoneNumber = '';
  Timer? _timer;
  final VerificationCodeUseCase _verificationCodeUseCase;
  late final ExceptionMessageMapper _exceptionMessageMapper;

  void _startTimer() {
    // Cancel any existing timer
    _timer?.cancel();

    // Create a new timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state;

      final remainingSeconds = currentState.when(
        initial: (seconds, _) => seconds,
        loading: (_) => 0,
        success: () => 0,
        error: (_, seconds, __) => seconds,
      );

      if (remainingSeconds > 0) {
        add(OtpVerificationEvent.updateTimer(remainingSeconds - 1));
      } else if (remainingSeconds == 0) {
        timer.cancel();
      }
    });
  }

  _onOtpChanged(_OnOtpChanged event, Emitter<OtpVerificationState> emit) {
    logD("state on update OTP $state");
    state.when(
      initial: (remainingSeconds, _) {
        emit(OtpVerificationState.initial(
          remainingSeconds: remainingSeconds,
          currentOtp: event.otp,
        ));

        // Auto-submit if OTP is complete
        if (event.otp.length == 6) {
          add(OtpVerificationEvent.submit(event.otp));
        }
      },
      loading: (_) {
        // Don't update during loading
      },
      success: () {
        // Don't update after success
      },
      error: (message, remainingSeconds, _) {
        emit(OtpVerificationState.error(
          message,
          remainingSeconds: remainingSeconds,
          currentOtp: event.otp,
        ));

        // // Auto-submit if OTP is complete
        if (event.otp.length == 6) {
          add(OtpVerificationEvent.submit(event.otp));
        }
      },
    );
  }

  _onSubmitOtp(SubmitOtpVerificationEvent event,
      Emitter<OtpVerificationState> emit) async {
    logD("_onSubmitOtp");
    final String currentOtp = state.when(
      initial: (_, currentOtp) => currentOtp,
      loading: (currentOtp) => currentOtp,
      success: () => '',
      error: (_, __, currentOtp) => currentOtp,
    );
    logD("_onSubmitOtp $currentOtp");
    // Only proceed if we have a 6-digit OTP
    // try {
    emit(OtpVerificationState.loading(currentOtp: currentOtp));
    // Simulate OTP verification
    logD("ApI call $currentOtp");
    return runBlocCatching(action: () async {
      await _verificationCodeUseCase.execute(VerificationCodeInput(
          phoneNumber: _phoneNumber, otpCode: currentOtp));
      _timer?.cancel();
      emit(const OtpVerificationState.success());
    }, doOnError: (e) async {
      logE("Error: $e");
      emit(OtpVerificationState.error(
        _exceptionMessageMapper.map(e),
        currentOtp: currentOtp,
        remainingSeconds: state.when(
          initial: (seconds, _) => seconds,
          loading: (_) => 0,
          success: () => 0,
          error: (_, seconds, __) => seconds,
        ),
      ));
    });

    // Replace with actual verification logic
    // if (currentOtp == '560000') {
    //   _timer?.cancel();
    //   emit(const OtpVerificationState.success());
    // } else {
    //   logE("'Invalid OTP',");
    //   emit(OtpVerificationState.error(
    //     'Invalid OTP',
    //     currentOtp: currentOtp,
    //     remainingSeconds: state.when(
    //       initial: (seconds, _) => seconds,
    //       loading: (_) => 0,
    //       success: () => 0,
    //       error: (_, seconds, __) => seconds,
    //     ),
    //   ));
    //}
    // } catch (e) {
    //   logE("'Invalid OTP' + ${e.toString()}");
    //   emit(OtpVerificationState.error(
    //     'Verification failed',
    //     currentOtp: currentOtp,
    //     remainingSeconds: state.when(
    //       initial: (seconds, _) => seconds,
    //       loading: (_) => 0,
    //       success: () => 0,
    //       error: (_, seconds, __) => seconds,
    //     ),
    //   ));
    // }
  }

  void _onResendOtp(ResendOtpVerificationEvent event,
      Emitter<OtpVerificationState> emit) async {
    // Reset timer and state
    emit(const OtpVerificationState.initial(
        remainingSeconds: 60, currentOtp: ''));
    _startTimer();

    // Simulate OTP resend
    try {
      await Future.delayed(const Duration(seconds: 1));
      // Add your actual OTP resend logic here
    } catch (e) {
      emit(OtpVerificationState.error(
        'Failed to resend OTP',
        remainingSeconds: 60,
        currentOtp: '',
      ));
    }
  }

  void _onUpdateTimer(
      UpdateTimerEvent event, Emitter<OtpVerificationState> emit) {
    state.when(
      initial: (_, currentOtp) {
        if (event.remainingSeconds >= 0) {
          emit(OtpVerificationState.initial(
            remainingSeconds: event.remainingSeconds,
            currentOtp: currentOtp,
          ));
        }
      },
      loading: (currentOtp) {
        // Don't update timer during loading
      },
      success: () {
        // Don't update timer after success
      },
      error: (message, _, currentOtp) {
        if (event.remainingSeconds >= 0) {
          emit(OtpVerificationState.error(
            message,
            remainingSeconds: event.remainingSeconds,
            currentOtp: currentOtp,
          ));
        }
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  _onStarted(_Started event, Emitter<OtpVerificationState> emit) {
    _phoneNumber = event.phoneNumber;
  }
}
