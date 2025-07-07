part of 'grade_section_bloc.dart';

@freezed
sealed class GradeSectionEvent with _$GradeSectionEvent {
  const factory GradeSectionEvent.started() = _Started;
  const factory GradeSectionEvent.getGrades(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String? sortBy,
      bool sortDescending) = _GetGrades;
}
