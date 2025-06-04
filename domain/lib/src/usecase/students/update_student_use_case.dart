
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'update_student_use_case.freezed.dart';

@Injectable()
class UpdateStudentUseCase extends BaseFutureUseCase<UpdateStudentInput, UpdateStudentOutput> {
  const UpdateStudentUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<UpdateStudentOutput> buildUseCase(UpdateStudentInput input) async {
    await _repository.updateStudent(input.schoolId, input.student);
    return UpdateStudentOutput();
  }
}

@freezed
abstract class UpdateStudentInput extends BaseInput with _$UpdateStudentInput {
  const UpdateStudentInput._();
  factory UpdateStudentInput({
    required int? schoolId,
    required StudentInfo student,
  }) = _UpdateStudentInput;
}

@freezed
abstract class UpdateStudentOutput extends BaseOutput with _$UpdateStudentOutput {
  const UpdateStudentOutput._();

  const factory UpdateStudentOutput({
    StudentInfo? student,
  }) = _UpdateStudentOutput;
}
