import 'package:dartz/dartz.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/helper/exception_handler/exception_message_mapper.dart';

part 'authentication_event.dart';

part 'authentication_state.dart';

part 'authentication_bloc.freezed.dart';

@Injectable()
class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState>
    with LogMixin {
  AuthenticationBloc(this._loginUseCase, this._forgotPasswordUseCase)
      : super(AuthenticationState.initial()) {
     _exceptionMessageMapper = ExceptionMessageMapper();
     on<AuthenticationEvent>((event, emit) async {
      switch (event) {
        case final _EmailChanged e:
          await _emailAddressChanged(e, emit);
        case final _PasswordChanged e:
          await _passwordChanged(e, emit);
        case final _ObscureTextChanged e:
          await _obscureTextChanged(e, emit);
        case final _SigninButtonPressed e:
          await _signInButtonPressed(e, emit);
        case final _ForgotPasswordButtonPressed e:
          await _forgotPasswordButtonPressed(e, emit);
        case final _UserPhoneNumberChanged e:
          await _userPhoneNumberChanged(e, emit);
        case final _Started e:
          await _initialState(e, emit);
        case final _ChangeAuthenticationMediumButtonPressed e:
          await _changeAuthenticationMediumButtonPressed(e, emit);
        case final _Navigated e:
          await _navigationCompleted(e, emit);
      }
    });
  }

  final LoginUseCase _loginUseCase;
  late final ExceptionMessageMapper _exceptionMessageMapper;
  final ForgotPasswordUseCase _forgotPasswordUseCase;

  _initialState(_Started _started, Emitter<AuthenticationState> emit) {
    emit(state.copyWith(
      authenticationMedium: _started.medium,
    ));
  }

  _emailAddressChanged(
      _EmailChanged event, Emitter<AuthenticationState> emit) async {
    emit(state.copyWith(
        credentials: state.credentials.copyWith(
          emailAddress: EmailAddress(event.emailAddress),
        ),
        failureOrSuccessOption: none(),
        showValidationError: true));
  }

  _passwordChanged(
      _PasswordChanged event, Emitter<AuthenticationState> emit) async {
    emit(state.copyWith(
      credentials: state.credentials.copyWith(
        password: Password(event.password),
      ),
      failureOrSuccessOption: none(),
    ));
  }

  _userPhoneNumberChanged(
      _UserPhoneNumberChanged event, Emitter<AuthenticationState> emit) async {
    emit(state.copyWith(
        credentials: state.credentials.copyWith(
          phoneNumber: UserPhoneNumber(event.phoneNumber.nsn),
        ),
        failureOrSuccessOption: none(),
        showValidationError: true));
  }

  _obscureTextChanged(
      _ObscureTextChanged event, Emitter<AuthenticationState> emit) async {
    emit(state.copyWith(
      hidePassword: !state.hidePassword,
    ));
  }

  _changeAuthenticationMediumButtonPressed(
      _ChangeAuthenticationMediumButtonPressed event,
      Emitter<AuthenticationState> emit) {
    switch (state.authenticationMedium) {
      case AuthenticationMedium.email:
        emit(state.copyWith(
          authenticationMedium: AuthenticationMedium.phone,
        ));
        break;
      case AuthenticationMedium.phone:
        emit(state.copyWith(
          authenticationMedium: AuthenticationMedium.email,
        ));
        break;
      case AuthenticationMedium.emailAndPassword:
        emit(state.copyWith(
          authenticationMedium: AuthenticationMedium.emailAndPassword,
        ));
        break;
    }
  }

  _signInButtonPressed(
      _SigninButtonPressed event, Emitter<AuthenticationState> emit) async {
    emit(state.copyWith(
        isSubmitting: true,
        failureOrSuccessOption: none(),
        errorMessage: null,
        successfulAuthenticated: false));
    try {
      logD("state.authenticationMedium ${state.authenticationMedium}");
      switch (state.authenticationMedium) {
        case AuthenticationMedium.email:
          if (state.credentials.failureOptionEmail.isNone()) {
            await _loginUseCase.execute(LoginInput(
                emailOrPhone: state.credentials,
                medium: state.authenticationMedium));
            return emit(state.copyWith(
                isSubmitting: false,
                failureOrSuccessOption: some(right(unit)),
                errorMessage: null,
                isValid: true,
                successfulAuthenticated: true));
          } else {
            emit(state.copyWith(
                isSubmitting: false,
                showValidationError: true,
                failureOrSuccessOption: some(left(
                  const AuthFailure.validationFailure(),
                )),
                errorMessage: null,
                successfulAuthenticated: false));
          }
        case AuthenticationMedium.phone:
          logD(
              "state.credentials.failureOptionPhone ${state.credentials.failureOptionPhone.isNone()}");
          if (state.credentials.failureOptionPhone.isNone()) {
            await _loginUseCase.execute(LoginInput(
                emailOrPhone: state.credentials,
                medium: state.authenticationMedium));
            return emit(state.copyWith(
                isSubmitting: false,
                failureOrSuccessOption: some(right(unit)),
                errorMessage: null,
                successfulAuthenticated: true));
          } else {
            emit(state.copyWith(
                isSubmitting: false,
                showValidationError: true,
                failureOrSuccessOption: some(left(
                  const AuthFailure.validationFailure(),
                )),
                errorMessage: null,
                successfulAuthenticated: false));
          }
        case AuthenticationMedium.emailAndPassword:
          if (state.credentials.failureOption.isNone()) {
            await _loginUseCase.execute(LoginInput(
                emailOrPhone: state.credentials,
                medium: state.authenticationMedium));

            return emit(state.copyWith(
                isSubmitting: false,
                failureOrSuccessOption: some(right(unit)),
                errorMessage: null,
                successfulAuthenticated: true));
          } else {
            emit(state.copyWith(
                isSubmitting: false,
                showValidationError: true,
                failureOrSuccessOption: some(left(
                  const AuthFailure.validationFailure(),
                )),
                errorMessage: null,
                successfulAuthenticated: false));
          }
      }
    } on AppException catch (e) {
      logD("Error $e");
      emit(state.copyWith(
          isSubmitting: false,
          showValidationError: false,
          failureOrSuccessOption: none(),
          errorMessage: _exceptionMessageMapper.map(e),
          successfulAuthenticated: false));
    }
    emit(state.copyWith(
        isSubmitting: false,
        showValidationError: true,
        failureOrSuccessOption: some(left(
          const AuthFailure.validationFailure(),
        )),
        errorMessage: null,
        successfulAuthenticated: false));
  }

  _navigationCompleted(
      _Navigated _navigated, Emitter<AuthenticationState> emit) {
    emit(state.copyWith(
      isSubmitting: false,
      showValidationError: false,
      failureOrSuccessOption: none(),
      errorMessage: null,
      successfulAuthenticated: false,
    ));
  }

   _forgotPasswordButtonPressed(_ForgotPasswordButtonPressed e, Emitter<AuthenticationState> emit) async {
     await _forgotPasswordUseCase.execute(ForgotPasswordInput(
        email: state.credentials.emailAddress.getOrCrash(),
      )).then((value) {
        emit(state.copyWith(
          isSubmitting: false,
          showValidationError: false,
          failureOrSuccessOption: some(right(unit)),
          errorMessage: null,
          successfulAuthenticated: true,
        ));
      }).catchError((error) {
        emit(state.copyWith(
          isSubmitting: false,
          showValidationError: false,
          failureOrSuccessOption: some(left(error)),
          errorMessage: _exceptionMessageMapper.map(error),
          successfulAuthenticated: false,
        ));
      });
   }
}
