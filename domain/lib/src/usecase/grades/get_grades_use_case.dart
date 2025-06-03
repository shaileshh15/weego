
import 'package:domain/domain.dart';
import 'package:domain/src/repository/students_repository.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_grades_use_case.freezed.dart';

@Injectable()
class GetGradesUseCase extends BaseFutureUseCase<GetGradesInput, GetGradesOutput> {
  const GetGradesUseCase(this._repository);
  final StudentsRepository _repository;

  @protected
  @override
  Future<GetGradesOutput> buildUseCase(GetGradesInput input) async {
    final output = await _repository.fetchGrades(input.schoolId, input.scheduleId, input.page, input.perPage);
    return GetGradesOutput(grades: output.data ?? [], nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetGradesInput extends BaseInput with _$GetGradesInput {
  const GetGradesInput._();
  factory GetGradesInput({
    required int? schoolId,
    required String? scheduleId,
    required int page,
    required int perPage,
  }) = _GetGradesInput;
}

@freezed
abstract class GetGradesOutput extends BaseOutput with _$GetGradesOutput {
  const GetGradesOutput._();

  const factory GetGradesOutput({
    @Default([]) List<Grade> grades,
    String? nextPageToken,
  }) = _GetGradesOutput;
}
