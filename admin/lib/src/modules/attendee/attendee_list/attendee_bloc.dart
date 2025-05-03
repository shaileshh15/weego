import 'package:bloc/bloc.dart';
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
      this._getAttendeesUseCase, this._roleUseCase)
      : super(const AttendeeState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<AttendeeEvent>((event, emit) async {
      await event.map(
          started: (e) async => _initial(e, emit),
          getAttendees: (e) async => _fetchAllAttendees(e, emit));
    });
  }

  final GetAttendeesUseCase _getAttendeesUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Attendee> query = [];
  late final ExceptionMessageMapper exceptionMessageMapper;

  // final int? schoolId;

  UserRole _userRole() {
    return _roleUseCase.execute(UserRoleInput()).role;
  }

  int? getSchoolId() {
    switch (_userRole()) {
      case UserRole.admin:
        return 2;
      case UserRole.schoolAdmin:
        return null;
    }
  }

  _initial(e, Emitter<AttendeeState> emit) {}

  _fetchAllAttendees(e, Emitter<AttendeeState> emit) {
    return runBlocCatching(action: () async {
      final response = await _getAttendeesUseCase.execute(GetAttendeesInput(
          schoolId: getSchoolId(),
          search: e.searchQuery,
          withoutVehicle: bool.parse(e.withoutVehicle.toLowerCase()),
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.attendees;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(_Loaded(PaginatedList(
            items: resultSet, nextPageToken: response.nextPageToken)));
      } else {
        emit(AttendeeState.empty(getSchoolId()));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(AttendeeState.error(exceptionMessageMapper.map(e)));
    });
  }
}
