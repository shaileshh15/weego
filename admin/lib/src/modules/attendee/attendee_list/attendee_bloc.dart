import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'attendee_event.dart';

part 'attendee_state.dart';

part 'attendee_bloc.freezed.dart';

@Injectable()
class AttendeeBloc extends Bloc<AttendeeEvent, AttendeeState> with LogMixin {
  AttendeeBloc(
      this._getAttendeesUseCase, this._deleteAttendeeUseCase, this._roleUseCase)
      : super(const AttendeeState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<AttendeeEvent>((event, emit) async {
      switch (event) {
        case _Started():
          await _initial(event, emit);
        case _GetAttendees():
          await _fetchAllAttendees(event, emit);
        case _DeleteAttendee():
          await _deleteAttendee(event, emit);
      }
    });
  }

  final GetAttendeesUseCase _getAttendeesUseCase;
  final DeleteAttendeeUseCase _deleteAttendeeUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Attendee> query = [];
  late final ExceptionMessageMapper exceptionMessageMapper;

  _initial(e, Emitter<AttendeeState> emit) {}

  _fetchAllAttendees(e, Emitter<AttendeeState> emit) {
    return runBlocCatching(action: () async {
      final schoolId = getSchoolId(_roleUseCase);
      final response = await _getAttendeesUseCase.execute(GetAttendeesInput(
          schoolId: schoolId,
          search: e.searchQuery,
          withoutVehicle: bool.parse(e.withoutVehicle.toLowerCase()),
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.attendees;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(AttendeeStateLoaded(
            PaginatedList(
                items: resultSet, nextPageToken: response.nextPageToken),
            schoolId));
      } else {
        emit(AttendeeState.empty(getSchoolId(_roleUseCase)));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(AttendeeState.error(exceptionMessageMapper.map(e)));
    });
  }

  _deleteAttendee(_DeleteAttendee event, Emitter<AttendeeState> emit) async {
    return runBlocCatching(action: () async {
      await _deleteAttendeeUseCase.execute(DeleteAttendeeInput(
          schoolId: getSchoolId(_roleUseCase), attendeeId: event.attendeeId));
    }, doOnError: (e) async {
      emit(AttendeeState.error(exceptionMessageMapper.map(e)));
    });
  }
}
