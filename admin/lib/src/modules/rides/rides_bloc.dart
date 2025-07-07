import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'rides_event.dart';

part 'rides_state.dart';

part 'rides_bloc.freezed.dart';

@Injectable()
class RidesBloc extends Bloc<RidesEvent, RidesState> {
  RidesBloc(this._roleUseCase, this._getRidesUseCase, this._getGradesUseCase)
      : super(const RidesState.initial()) {
    on<RidesEvent>((event, emit) async {
      await switch (event) {
            _Started e => _initial(e, emit),
            _FetchAllRides e => _fetchAllRides(e, emit),
          };
    });
  }

  final GetRidesUseCase _getRidesUseCase;
  final GetGradesUseCase _getGradesUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Trip> query = [];

  _fetchAllRides(_FetchAllRides e, Emitter<RidesState> emit) async {
    return runBlocCatching(action: () async {
      final response = await _getRidesUseCase.execute(GetRidesInput(
          schoolId: getSchoolId(_roleUseCase),
          status: e.status,
          routeId: null,
          vehicleId: null,
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.rides;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(Loaded(PaginatedList(
            items: resultSet, nextPageToken: response.nextPageToken)));
      } else {
        emit(RidesState.empty(getSchoolId(_roleUseCase)));
      }
    });
  }

  _initial(_Started e, Emitter<RidesState> emit) {}

  //
  // _fetchAllGrades(_FetchAllRides e, Emitter<RidesState> emit) async {
  //   return runBlocCatching(action: () async {
  //     final response = await _getGradesUseCase.execute(GetGradesInput(
  //         schoolId: getSchoolId(),
  //         scheduleId: null,
  //         page: 1,
  //         perPage: 100));
  //     emit(_Loaded(PaginatedList(
  //         items: resultSet, nextPageToken: response.nextPageToken)));
  //   });
  // }
}
