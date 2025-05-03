



import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'add_student_use_case.freezed.dart';

@Injectable()
class AddStudentUseCase extends BaseFutureUseCase<AddStudentInput, AddStudentOutput> {
  const AddStudentUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<AddStudentOutput> buildUseCase(AddStudentInput input) async {
    await _repository.addStudent(input.schoolId, input.student);
    return AddStudentOutput();
  }
}

@freezed
class AddStudentInput extends BaseInput with _$AddStudentInput {
  factory AddStudentInput({
    required int? schoolId,
    required StudentInfo student,
  }) = _AddStudentInput;
}

@freezed
class AddStudentOutput extends BaseOutput with _$AddStudentOutput {
  const AddStudentOutput._();

  const factory AddStudentOutput({
     StudentInfo? student,
  }) = _AddStudentOutput;
}
