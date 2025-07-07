part of 'student_details_bloc.dart';

@freezed
sealed class StudentDetailsEvent with _$StudentDetailsEvent {
  const factory StudentDetailsEvent.started(int studentId) = _Started;
}
