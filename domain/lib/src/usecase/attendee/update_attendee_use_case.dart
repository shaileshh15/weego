import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'update_attendee_use_case.freezed.dart';

@injectable
class UpdateAttendeeUseCase extends BaseFutureUseCase<UpdateAttendeeInput, UpdateAttendeeOutput> {
  const UpdateAttendeeUseCase(this._repository);
  final AttendeeRepository _repository;

  @protected
  @override
  Future<UpdateAttendeeOutput> buildUseCase(UpdateAttendeeInput input) async {
    await _repository.updateAttendee(input.attendee);
    return UpdateAttendeeOutput();
  }
}

@freezed
abstract class UpdateAttendeeInput extends BaseInput with _$UpdateAttendeeInput {
  const UpdateAttendeeInput._();
  factory UpdateAttendeeInput({
    required int? schoolId,
    required Attendee attendee,
  }) = _UpdateAttendeeInput;
}

@freezed
abstract class UpdateAttendeeOutput extends BaseOutput with _$UpdateAttendeeOutput {
  const UpdateAttendeeOutput._();

  const factory UpdateAttendeeOutput({
    Attendee? attendee,
  }) = _UpdateAttendeeOutput;
}
