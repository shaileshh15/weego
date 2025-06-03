import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_students_use_case.freezed.dart';

@Injectable()
class GetStudentsUseCase extends BaseFutureUseCase<GetStudentsInput, GetStudentsOutput> {
  const GetStudentsUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<GetStudentsOutput> buildUseCase(GetStudentsInput input) async {
    final output = await _repository.fetchStudents(input.schoolId, input.search, input.page, input.perPage);
    return GetStudentsOutput(students: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetStudentsInput extends BaseInput with _$GetStudentsInput {
  const GetStudentsInput._();
  factory GetStudentsInput({
    required int? schoolId,
    required String? search,
    required int page,
    required int perPage,
  }) = _GetStudentsInput;
}

@freezed
abstract class GetStudentsOutput extends BaseOutput with _$GetStudentsOutput {
  const GetStudentsOutput._();

  const factory GetStudentsOutput({
    @Default([]) List<StudentInfo> students,
    String? nextPageToken,
  }) = _GetStudentsOutput;
}
