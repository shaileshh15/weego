part of 'attendee_bloc.dart';

@freezed
sealed class AttendeeEvent with _$AttendeeEvent {
  const factory AttendeeEvent.started() = _Started;

  const factory AttendeeEvent.getAttendees(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String withoutVehicle,
      String? sortBy,
      bool sortDescending) = _GetAttendees;

  const factory AttendeeEvent.deleteAttendee(
      int attendeeId) = _DeleteAttendee;
}
