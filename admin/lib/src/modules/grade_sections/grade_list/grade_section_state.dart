part of 'grade_section_bloc.dart';

@freezed
sealed class GradeSectionState with _$GradeSectionState {
  const factory GradeSectionState.initial() = GradeSectionStateInitial;

  const factory GradeSectionState.loaded(PaginatedList<Grade> grades, int? schoolId) =
  GradeSectionStateLoaded;

  const factory GradeSectionState.error(String message) = GradeSectionStateError;

  const factory GradeSectionState.empty(int? schoolId) =
  GradeSectionStateEmpty;
}
