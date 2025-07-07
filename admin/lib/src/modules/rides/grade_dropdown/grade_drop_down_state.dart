part of 'grade_drop_down_bloc.dart';

@freezed
sealed class GradeDropDownState with _$GradeDropDownState {
  const factory GradeDropDownState.initial() = _Initial;
}
