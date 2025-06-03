part of 'parent_bloc.dart';

@freezed
sealed class ParentState with _$ParentState {
  factory ParentState.initial(Parents parent) => ParentState(
        parentInfo: parent,
        isFormValid: false,
      );

  const factory ParentState({
    required Parents parentInfo,
    required bool isFormValid,
  }) = _AddStudentFormState;
}
