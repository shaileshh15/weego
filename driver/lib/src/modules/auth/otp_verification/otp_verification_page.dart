import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:driver/src/navigation/app_router.dart';
import 'package:pinput/pinput.dart';
import 'package:shared/shared.dart';

@RoutePage()
class OtpVerificationPage extends StatelessWidget implements AutoRouteWrapper {
  const OtpVerificationPage({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OTP Verification'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Enter Verification Code',
                style: TextStyle().styleProximaNova(
                  context,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Pinput(
                length: 6,
                defaultPinTheme: PinTheme(
                  width: 56,
                  height: 56,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                onChanged: (value) {
                  context
                      .read<OtpVerificationBloc>()
                      .add(OtpVerificationEvent.onOtpChanged(otp: value));
                },
                // onCompleted: (pin) {
                //   context
                //       .read<OtpVerificationBloc>()
                //       .add(OtpVerificationEvent.submit());
                // },
              ),
              const SizedBox(height: 20),
              const Text(
                'We have send the verification code message to your registered mobile number.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              _buildTimerWidget(context),
              const SizedBox(height: 20),
              _errorWidget(context),
              const Spacer(),
              _buildVerifyButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerWidget(BuildContext context) {
    return BlocBuilder<OtpVerificationBloc, OtpVerificationState>(
      builder: (context, state) {
        String formatTime(int seconds) {
          int minutes = seconds ~/ 60;
          int remainingSeconds = seconds % 60;
          return '${minutes.toString().padLeft(1, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
        }

        return state.when(
          initial: (remainingSeconds, _) => TextButton(
            onPressed: remainingSeconds > 0
                ? null
                : () {
                    context
                        .read<OtpVerificationBloc>()
                        .add(const OtpVerificationEvent.resend());
                  },
            child: Text(
              remainingSeconds > 0
                  ? 'Resend OTP (${formatTime(remainingSeconds)} Sec)'
                  : 'Resend OTP',
              style: TextStyle().styleProximaNova(
                context,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: remainingSeconds > 0
                    ? context.theme.colorScheme.onSurface.withValues(alpha: 0.8)
                    : context.theme.colorScheme.primary,
              ),
            ),
          ),
          loading: (_) => Text(
            'Sending...',
            textAlign: TextAlign.center,
            style: TextStyle().styleProximaNova(context,
                color:
                    context.theme.colorScheme.onSurface.withValues(alpha: 0.8)),
          ),
          success: () => const SizedBox.shrink(),
          error: (message, remainingSeconds, _) => TextButton(
            onPressed: remainingSeconds > 0
                ? null
                : () {
                    context
                        .read<OtpVerificationBloc>()
                        .add(const OtpVerificationEvent.resend());
                  },
            child: Text(
              remainingSeconds > 0
                  ? 'Resend OTP (${formatTime(remainingSeconds)} Sec)'
                  : 'Resend OTP',
              style: TextStyle().styleProximaNova(
                context,
                color: remainingSeconds > 0
                    ? context.theme.colorScheme.onSurface.withValues(alpha: 0.8)
                    : context.theme.colorScheme.primary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVerifyButton(BuildContext context) {
    return BlocBuilder<OtpVerificationBloc, OtpVerificationState>(
      builder: (context, state) {
        return ElevatedButton(
          onPressed: state.maybeWhen(
            loading: (_) => null,
            initial: (remainingSeconds, currentOtp) {
              // Auto-submit if OTP is complete
              if (currentOtp.length == 6) {
                return () {
                  context
                      .read<OtpVerificationBloc>()
                      .add(OtpVerificationEvent.submit(currentOtp));
                };
              }
              return null;
            },
            // error: (errorMessage, remainingSeconds, currentOtp) {
            //   // Auto-submit if OTP is complete
            //   if (currentOtp.length == 6) {
            //     return () {
            //       context
            //           .read<OtpVerificationBloc>()
            //           .add(OtpVerificationEvent.submit(currentOtp));
            //     };
            //   }
            //   return null;
            // },
            success: () {
              context.router.replaceAll([DashboardRoute()]);
              return null;
            },
            orElse: () => () {
              // Manual verification trigger
              context
                  .read<OtpVerificationBloc>()
                  .add(OtpVerificationEvent.submit(""));
            },
          ),
          child: state.when(
            loading: (_) => CircularProgressIndicator(
                color: context.theme.colorScheme.onPrimary),
            initial: (
              _,
              __,
            ) =>
                Text(
              'Verify',
              style: TextStyle().descriptionStyle(
                context,
                fontSize: 16,
                color: context.theme.colorScheme.onPrimary,
              ),
            ),
            success: () => const Text(
              'Verify',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            error: (_, __, ___) => const Text(
              'Verify',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _errorWidget(BuildContext context) {
    return BlocBuilder<OtpVerificationBloc, OtpVerificationState>(
      builder: (BuildContext context, OtpVerificationState state) {
        return state.maybeWhen(
          error: (errorMessage, _, __) {
            // print("error state loading. $state");
            return Card(
              color: context.theme.colorScheme.errorContainer,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  errorMessage,
                  style: TextStyle(
                    color: context.theme.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance
          .get<OtpVerificationBloc>()
          ..add(OtpVerificationEvent.started(phoneNumber)),
      child: this, // this as the child Important!
    );
  }
}
