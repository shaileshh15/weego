part of 'grade_section_bloc.dart';

@freezed
class GradeSectionState with _$GradeSectionState {
  const factory GradeSectionState.initial() = _Initial;

  const factory GradeSectionState.loaded(PaginatedList<Grade> grades, int? schoolId) =
  _Loaded;

  const factory GradeSectionState.error(String message) = _Error;

  const factory GradeSectionState.empty(int? schoolId) =
  _Empty;
}
