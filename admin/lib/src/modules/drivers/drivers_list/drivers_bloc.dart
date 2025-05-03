import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'drivers_event.dart';

part 'drivers_state.dart';

part 'drivers_bloc.freezed.dart';

@Injectable()
class DriversBloc extends Bloc<DriversEvent, DriversState> with LogMixin {
  DriversBloc(this._getDriversUseCase, this._roleUseCase)
      : super(const DriversState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<DriversEvent>((event, emit) async {
      await event.map(
          started: (e) async => _initial(e, emit),
          getDrivers: (e) async => _fetchAllStudents(e, emit));
    });
  }

  final GetDriversUseCase _getDriversUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Driver> query = [];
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

  _fetchAllStudents(e, Emitter<DriversState> emit) async {
    return runBlocCatching(action: () async {
      final response = await _getDriversUseCase.execute(GetDriversInput(
          schoolId: getSchoolId(),
          search: e.searchQuery,
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.drivers;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(_Loaded(PaginatedList(
            items: resultSet, nextPageToken: response.nextPageToken)));
      } else {
        emit(DriversState.empty(getSchoolId()));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(DriversState.error(exceptionMessageMapper.map(e)));
    });
  }

  _initial(e, Emitter<DriversState> emit) {}
}
