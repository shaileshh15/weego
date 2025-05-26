part of 'routes_bloc.dart';

@freezed
class RoutesState with _$RoutesState {
  const factory RoutesState.initial() = _Initial;

  const factory RoutesState.loaded(PaginatedList<Routes> routes, int? schoolId) =
  _Loaded;

  const factory RoutesState.error(String message) = _Error;

  const factory RoutesState.empty(int? schoolId) =
  _Empty;
}
