


import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'delete_student_use_case.freezed.dart';

@Injectable()
class DeleteStudentUseCase extends BaseFutureUseCase<DeleteStudentInput, DeleteStudentOutput> {
  const DeleteStudentUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<DeleteStudentOutput> buildUseCase(DeleteStudentInput input) async {
    await _repository.deleteStudent(input.schoolId, input.studentId);
    return DeleteStudentOutput();
  }
}

@freezed
abstract class DeleteStudentInput extends BaseInput with _$DeleteStudentInput {
  const DeleteStudentInput._();
  factory DeleteStudentInput({
    required int? schoolId,
    required int studentId,
  }) = _DeleteStudentInput;
}

@freezed
abstract class DeleteStudentOutput extends BaseOutput with _$DeleteStudentOutput {
  const DeleteStudentOutput._();

  const factory DeleteStudentOutput({
    StudentInfo? student,
  }) = _DeleteStudentOutput;
}
