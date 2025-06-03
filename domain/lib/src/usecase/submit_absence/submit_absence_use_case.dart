
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_absence_use_case.freezed.dart';

@Injectable()
class SubmitAbsenceUseCase extends BaseFutureUseCase<SubmitAbsenceInput, SubmitAbsenceOutput> {
  const SubmitAbsenceUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<SubmitAbsenceOutput> buildUseCase(SubmitAbsenceInput input) async {
    await _repository.submitAbsenceNotification(input.absence);
    return SubmitAbsenceOutput();
  }
}

@freezed
abstract class SubmitAbsenceInput extends BaseInput with _$SubmitAbsenceInput {
  const SubmitAbsenceInput._();
  factory SubmitAbsenceInput({
    required Absence absence,
  }) = _SubmitAbsenceInput;
}

@freezed
abstract class SubmitAbsenceOutput extends BaseOutput with _$SubmitAbsenceOutput {
  const SubmitAbsenceOutput._();

  const factory SubmitAbsenceOutput() = _SubmitAbsenceOutput;
}
