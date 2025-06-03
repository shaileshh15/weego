part of 'routes_bloc.dart';

@freezed
sealed class RoutesState with _$RoutesState {
  const factory RoutesState.initial() = Initial;

  const factory RoutesState.loaded(PaginatedList<Routes> routes, int? schoolId) =
  Loaded;

  const factory RoutesState.error(String message) = Error;

  const factory RoutesState.empty(int? schoolId) =
  Empty;
}
