part of 'student_profile_bloc.dart';

@freezed
sealed class StudentProfileState with _$StudentProfileState {
  const factory StudentProfileState.initial() = Initial;
  const factory StudentProfileState.loading() = Loading;
  const factory StudentProfileState.loaded(StudentInfo studentProfile) = Loaded;
  const factory StudentProfileState.error(String message) = Error;

  const factory StudentProfileState.sendingNotification(StudentInfo studentProfile) = SendingNotification;
  const factory StudentProfileState.notificationSent(StudentInfo studentProfile, String message) = NotificationSent;
  const factory StudentProfileState.notificationError(StudentInfo studentProfile, String error) = NotificationError;
}