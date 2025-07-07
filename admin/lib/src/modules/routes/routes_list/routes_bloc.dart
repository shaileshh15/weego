import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:paged_datatable/paged_datatable.dart';
import 'package:shared/shared.dart';

import '../../students/student_list/students_bloc.dart';

part 'routes_event.dart';

part 'routes_state.dart';

part 'routes_bloc.freezed.dart';

@Injectable()
class RoutesBloc extends Bloc<RoutesEvent, RoutesState> with LogMixin {
  RoutesBloc(this._getRoutesUseCase, this._roleUseCase,
      this._autoAssignStudentsUseCase, this._autoGenerateRouteUseCase)
      : super(RoutesState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<RoutesEvent>((event, emit) async {
      switch (event) {
        case _Started _:
          await _initial(event, emit);
        case _GetRoutes _:
          await _fetchAllRoutes(event, emit);
        case _AutoGenerateRoute _:
          await _autoGenerateRoute(event, emit);
      }
    });
  }

  final GetRoutesUseCase _getRoutesUseCase;
  final AutoGenerateRouteUseCase _autoGenerateRouteUseCase;
  final AutoAssignStudentsUseCase _autoAssignStudentsUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<Routes> query = [];

  @override
  Future<void> close() {
    // Dispose the controller when the bloc is closed
    state.tableController.dispose();
    return super.close();
  }

  _initial(e, Emitter<RoutesState> emit) {
    //emit(RoutesState.initial());
   // add(RoutesEvent.getRoutes(PagingConstants.itemsPerPage, "1", "", "", true));
  }

  // This function is called when the event is triggered auto assign route
  _autoGenerateRoute(e, Emitter<RoutesState> emit) {
    return runBlocCatching(action: () async {
      final response = await _autoGenerateRouteUseCase
          .execute(AutoGenerateRouteInput(schoolId: getSchoolId(_roleUseCase)));
      emit(state.copyWith(status: BlocStatus.loaded, errorMessage: null));
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      // can we apply delay here
      await Future.delayed(const Duration(seconds: 1));
      //state.tableController.dispose();
      emit(state.copyWith(
          errorMessage: exceptionMessageMapper.map(e)));
    });
  }

  _fetchAllRoutes(e, Emitter<RoutesState> emit) {
    return runBlocCatching(action: () async {
      final schoolId = getSchoolId(_roleUseCase);
      final response = await _getRoutesUseCase.execute(GetRoutesInput(
          schoolId: schoolId,
          search: e.searchQuery ?? "",
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.routes;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(state.copyWith(
            status: BlocStatus.loaded,
            routes: PaginatedList(
                items: resultSet, nextPageToken: response.nextPageToken),
            schoolId: schoolId));
      } else {
        emit(state.copyWith(
            status: BlocStatus.empty, schoolId: getSchoolId(_roleUseCase)));
      }
    }, doOnError: (e) async {
      emit(state.copyWith(
          status: BlocStatus.error,
          errorMessage: exceptionMessageMapper.map(e)));
    });
  }
}
