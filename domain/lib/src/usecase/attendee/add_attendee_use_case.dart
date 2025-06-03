import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'add_attendee_use_case.freezed.dart';

@Injectable()
class AddAttendeeUseCase
    extends BaseFutureUseCase<AddAttendeeInput, AddAttendeeOutput> {
  const AddAttendeeUseCase(this._repository);

  final AttendeeRepository _repository;

  @protected
  @override
  Future<AddAttendeeOutput> buildUseCase(AddAttendeeInput input) async {
    await _repository.addAttendee(input.schoolId, input.attendee);
    return AddAttendeeOutput();
  }
}

@freezed
abstract class AddAttendeeInput extends BaseInput with _$AddAttendeeInput {
  const AddAttendeeInput._();
  factory AddAttendeeInput({
    required int? schoolId,
    required Attendee attendee,
  }) = _AddAttendeeInput;
}

@freezed
abstract class AddAttendeeOutput extends BaseOutput with _$AddAttendeeOutput {
  const AddAttendeeOutput._();

  const factory AddAttendeeOutput({
    Attendee? attendee,
  }) = _AddAttendeeOutput;
}
