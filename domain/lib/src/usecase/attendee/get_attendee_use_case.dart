import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_attendee_use_case.freezed.dart';

@injectable
class GetAttendeeUseCase
    extends BaseFutureUseCase<GetAttendeeInput, GetAttendeeOutput> {
  const GetAttendeeUseCase(this._repository);

  final AttendeeRepository _repository;

  @protected
  @override
  Future<GetAttendeeOutput> buildUseCase(GetAttendeeInput input) async {
    final output = await _repository.getAttendee(input.attendeeId);
    return GetAttendeeOutput(attendee: output);
  }
}

@freezed
abstract class GetAttendeeInput extends BaseInput with _$GetAttendeeInput {
  const GetAttendeeInput._();

  factory GetAttendeeInput({
    required int attendeeId,
  }) = _GetAttendeeInput;
}

@freezed
abstract class GetAttendeeOutput extends BaseOutput with _$GetAttendeeOutput {
  const GetAttendeeOutput._();

  const factory GetAttendeeOutput({
    @Default(Attendee()) Attendee attendee,
  }) = _GetAttendeeOutput;
}
