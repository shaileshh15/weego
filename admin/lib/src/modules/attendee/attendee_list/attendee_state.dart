part of 'attendee_bloc.dart';

@freezed
sealed class AttendeeState with _$AttendeeState {
  const factory AttendeeState.initial() = AttendeeStateInitial;

  const factory AttendeeState.loaded(PaginatedList<Attendee> attendees, int? schoolId) =
  AttendeeStateLoaded;

  const factory AttendeeState.error(String message) = AttendeeStateError;

  const factory AttendeeState.empty(int? schoolId) =
  AttendeeStateEmpty;
}
