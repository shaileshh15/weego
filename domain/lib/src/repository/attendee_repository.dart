import 'package:domain/domain.dart';

abstract class AttendeeRepository {

  Future<PagedList<Attendee>> fetchAttendees(
      int? schoolId, String? searchText, bool withoutVehicle, int page, int perPage);

  Future<void> addAttendee(int? schoolId, Attendee attendee);

  Future<Attendee> getAttendee(int attendeeId);

  Future<void> updateAttendee(Attendee attendee);

  Future<void> deleteAttendee(int attendeeId);
}
