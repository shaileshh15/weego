part of 'attendee_bloc.dart';

@freezed
class AttendeeState with _$AttendeeState {
  const factory AttendeeState.initial() = _Initial;

  const factory AttendeeState.loaded(PaginatedList<Attendee> attendees) =
  _Loaded;

  const factory AttendeeState.error(String message) = _Error;

  const factory AttendeeState.empty(int? schoolId) =
  _Empty;
}
