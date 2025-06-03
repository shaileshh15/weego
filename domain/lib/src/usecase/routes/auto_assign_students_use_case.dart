


import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auto_assign_students_use_case.freezed.dart';

@Injectable()
class AutoAssignStudentsUseCase
    extends BaseFutureUseCase<AutoAssignStudentsInput, AutoAssignStudentsOutput> {
  const AutoAssignStudentsUseCase(this._repository);

  final RoutesRepository _repository;

  @protected
  @override
  Future<AutoAssignStudentsOutput> buildUseCase(AutoAssignStudentsInput input) async {
    final output = await _repository.autoAssignStudents(input.schoolId);
    return AutoAssignStudentsOutput(message: output);
  }
}

@freezed
abstract class AutoAssignStudentsInput extends BaseInput with _$AutoAssignStudentsInput {
  const AutoAssignStudentsInput._();
  factory AutoAssignStudentsInput({
    required int? schoolId,
  }) = _AutoAssignStudentsInput;
}

@freezed
abstract class AutoAssignStudentsOutput extends BaseOutput with _$AutoAssignStudentsOutput {
  const AutoAssignStudentsOutput._();

  const factory AutoAssignStudentsOutput({
    @Default("") String message,
  }) = _AutoAssignStudentsOutput;
}
