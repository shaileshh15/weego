part of 'student_details_bloc.dart';

@freezed
sealed class StudentDetailsState with _$StudentDetailsState {
  const factory StudentDetailsState.initial() = Initial;

  const factory StudentDetailsState.loaded(StudentInfo student) = Loaded;

  const factory StudentDetailsState.loading() = Loading;

  const factory StudentDetailsState.error(String message) = Error;
}
