import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: AttendeeRepository)
class AttendeeRepositoryImpl with LogMixin implements AttendeeRepository {
  AttendeeRepositoryImpl(
    this._appApiService,
  );

  final AppApiService _appApiService;

  @override
  Future<PagedList<Attendee>> fetchAttendees(
      int? schoolId, String? searchText, bool withoutVehicle, int page, int perPage) async {
    final output = await _appApiService.fetchAllAttendees(
        schoolId, searchText, withoutVehicle, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<void> addAttendee(int? schoolId, Attendee attendee) async {
    await _appApiService.addAttendee(schoolId, attendee);
  }

  @override
  Future<Attendee> getAttendee(int attendeeId) async {
    final output = await _appApiService.fetchAttendee(attendeeId);
    return output.data ?? Attendee();
  }

  @override
  Future<void> updateAttendee(Attendee attendee) async {
    await _appApiService.updateAttendee(attendee);
  }

  @override
  Future<void> deleteAttendee(int attendeeId) async {
    await _appApiService.deleteAttendee(attendeeId);
  }
}
