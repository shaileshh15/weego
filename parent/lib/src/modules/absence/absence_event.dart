part of 'absence_bloc.dart';

@freezed
sealed class AbsenceEvent with _$AbsenceEvent {
  const factory AbsenceEvent.initialize(int studentId) = _Initialize;
  const factory AbsenceEvent.changeMonth(DateTime month) = _ChangeMonth;
  const factory AbsenceEvent.selectDate(DateTime date) = _SelectDate;
  const factory AbsenceEvent.selectCategory(AbsenceCategory category) = _SelectCategory;
  const factory AbsenceEvent.submitNotification() = _SubmitNotification;
}
