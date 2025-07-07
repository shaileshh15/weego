
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'delete_attendee_use_case.freezed.dart';

@injectable
class DeleteAttendeeUseCase extends BaseFutureUseCase<DeleteAttendeeInput, DeleteAttendeeOutput> {
  const DeleteAttendeeUseCase(this._repository);
  final AttendeeRepository _repository;

  @protected
  @override
  Future<DeleteAttendeeOutput> buildUseCase(DeleteAttendeeInput input) async {
    await _repository.deleteAttendee(input.attendeeId);
    return DeleteAttendeeOutput();
  }
}

@freezed
abstract class DeleteAttendeeInput extends BaseInput with _$DeleteAttendeeInput {
  const DeleteAttendeeInput._();
  factory DeleteAttendeeInput({
    required int? schoolId,
    required int attendeeId,
  }) = _DeleteAttendeeInput;
}

@freezed
abstract class DeleteAttendeeOutput extends BaseOutput with _$DeleteAttendeeOutput {
  const DeleteAttendeeOutput._();

  const factory DeleteAttendeeOutput({
    Attendee? attendee,
  }) = _DeleteAttendeeOutput;
}
