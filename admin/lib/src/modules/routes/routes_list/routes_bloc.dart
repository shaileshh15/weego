import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'routes_event.dart';

part 'routes_state.dart';

part 'routes_bloc.freezed.dart';

@Injectable()
class RoutesBloc extends Bloc<RoutesEvent, RoutesState> with LogMixin {
  RoutesBloc(this._getRoutesUseCase, this._roleUseCase)
      : super(const RoutesState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<RoutesEvent>((event, emit) async {
      await event.map(
          started: (e) async => _initial(e, emit),
          getRoutes: (e) async => _fetchAllRoutes(e, emit));
    });
  }

  final GetRoutesUseCase _getRoutesUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<Routes> query = [];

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

  _initial(e, Emitter<RoutesState> emit) {}

  _fetchAllRoutes(e, Emitter<RoutesState> emit) {
    return runBlocCatching(action: () async {
      final response = await _getRoutesUseCase.execute(GetRoutesInput(
          schoolId: getSchoolId(),
          search: e.searchQuery,
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.routes;
      var resultSet = query.take(e.pageSize + 1).toList();
      if (resultSet.isNotEmpty) {
        emit(_Loaded(PaginatedList(
            items: resultSet, nextPageToken: response.nextPageToken)));
      } else {
        emit(RoutesState.empty(getSchoolId()));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(RoutesState.error(exceptionMessageMapper.map(e)));
    });
  }
}
