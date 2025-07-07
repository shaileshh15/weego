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
  DriversBloc(this._getDriversUseCase, this._roleUseCase, this._deleteDriverUseCase)
      : super(const DriversState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<DriversEvent>((event, emit) async {
      await switch (event) {
        _Started _ => _initial(event, emit),
        _GetDrivers _ => _fetchAllStudents(event, emit),
        _DeleteDriver _ => _deleteDriver(event, emit),
      };
    });
  }

  final GetDriversUseCase _getDriversUseCase;
  final DeleteDriverUseCase _deleteDriverUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Driver> query = [];
  late final ExceptionMessageMapper exceptionMessageMapper;

  _fetchAllStudents(e, Emitter<DriversState> emit) async {
    final schoolId = getSchoolId(_roleUseCase);
    return runBlocCatching(action: () async {
      final response = await _getDriversUseCase.execute(GetDriversInput(
          schoolId: schoolId,
          search: e.searchQuery,
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.drivers;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(DriversStateLoaded(
            PaginatedList(
                items: resultSet, nextPageToken: response.nextPageToken),
            schoolId));
      } else {
        emit(DriversState.empty(getSchoolId(_roleUseCase)));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(DriversState.error(exceptionMessageMapper.map(e)));
    });
  }

  _initial(e, Emitter<DriversState> emit) {}

  _deleteDriver(event, Emitter<DriversState> emit) {
    return runBlocCatching(action: () async {
      await _deleteDriverUseCase.execute(DeleteDriverInput(
          schoolId: getSchoolId(_roleUseCase), driverId: event.driverId));
    }, doOnError: (e) async {
      emit(DriversState.error(exceptionMessageMapper.map(e)));
    });
  }
}
