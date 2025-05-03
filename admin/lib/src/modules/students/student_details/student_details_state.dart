part of 'student_details_bloc.dart';

@freezed
class StudentDetailsState with _$StudentDetailsState {
  const factory StudentDetailsState.initial() = _Initial;

  const factory StudentDetailsState.loaded(StudentInfo student) = _Loaded;

  const factory StudentDetailsState.loading() = _Loading;

  const factory StudentDetailsState.error(String message) = _Error;
}
