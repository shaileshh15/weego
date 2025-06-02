part of 'student_profile_bloc.dart';

@freezed
class StudentProfileState with _$StudentProfileState {
  const factory StudentProfileState.initial() = _Initial;
  const factory StudentProfileState.loading() = _Loading;
  const factory StudentProfileState.loaded(StudentInfo studentProfile) = _Loaded;
  const factory StudentProfileState.error(String message) = _Error;

  const factory StudentProfileState.sendingNotification(StudentInfo studentProfile) = _SendingNotification;
  const factory StudentProfileState.notificationSent(StudentInfo studentProfile, String message) = _NotificationSent;
  const factory StudentProfileState.notificationError(StudentInfo studentProfile, String error) = _NotificationError;
}