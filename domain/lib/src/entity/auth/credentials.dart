import 'package:dartz/dartz.dart';
import 'package:domain/src/core/value_failure.dart';
import 'package:domain/src/core/value_objects.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'credentials.freezed.dart';

@freezed
sealed class Credentials with _$Credentials {
  const Credentials._();

  const factory Credentials({
    required EmailAddress emailAddress,
    required Password password,
    required UserPhoneNumber phoneNumber,
  }) = _Credentials;

  factory Credentials.empty() {
    return Credentials(
      emailAddress: EmailAddress(''),
      password: Password(''),
      phoneNumber: UserPhoneNumber(''),
    );
  }


  Option<ValueFailure<dynamic>> get failureOption => emailAddress.failureOrUnit
      .andThen(password.failureOrUnit)
      .fold((f) => some(f), (_) => none());

  Option<ValueFailure<dynamic>> get failureOptionPhone => phoneNumber.failureOrUnit
      .fold((f) => some(f), (_) => none());

  Option<ValueFailure<dynamic>> get failureOptionEmail => emailAddress.failureOrUnit
      .fold((f) => some(f), (_) => none());
}
