
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_student_use_case.freezed.dart';

@Injectable()
class GetStudentUseCase extends BaseFutureUseCase<GetStudentInput, GetStudentOutput> {
  const GetStudentUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<GetStudentOutput> buildUseCase(GetStudentInput input) async {
    final output = await _repository.getStudent(input.schoolId, input.studentId);
    return GetStudentOutput(students: output);
  }
}

@freezed
abstract class GetStudentInput extends BaseInput with _$GetStudentInput {
  const GetStudentInput._();
  factory GetStudentInput({
    required int? schoolId,
    required int studentId,
  }) = _GetStudentInput;
}

@freezed
abstract class GetStudentOutput extends BaseOutput with _$GetStudentOutput {
  const GetStudentOutput._();

  const factory GetStudentOutput({
    @Default(StudentInfo.empty) StudentInfo students,
  }) = _GetStudentOutput;
}
