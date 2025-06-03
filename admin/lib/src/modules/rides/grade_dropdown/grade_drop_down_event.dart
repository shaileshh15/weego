part of 'grade_drop_down_bloc.dart';

@freezed
sealed class GradeDropDownEvent with _$GradeDropDownEvent {
  const factory GradeDropDownEvent.started() = _Started;
}
