part of 'student_profile_bloc.dart';

@freezed
sealed class StudentProfileEvent with _$StudentProfileEvent {
  const factory StudentProfileEvent.loadStudentProfile(int studentId, StudentInfo? studentInfo) = _LoadStudentProfile;
  const factory StudentProfileEvent.sendAbsenceNotification(int studentId) = _SendAbsenceNotification;
}