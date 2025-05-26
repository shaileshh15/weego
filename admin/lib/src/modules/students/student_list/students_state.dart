part of 'students_bloc.dart';

@freezed
class StudentsState with _$StudentsState {
  const factory StudentsState.initial() = _Initial;

  const factory StudentsState.loaded(PaginatedList<StudentInfo> students, int? schoolId) =
      _Loaded;

  const factory StudentsState.empty(int? schoolId) =
  _Empty;

  const factory StudentsState.error(String message) = _Error;
}
