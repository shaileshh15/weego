part of 'routes_bloc.dart';

@freezed
sealed class RoutesState with _$RoutesState {
  // const factory RoutesState.initial() = Initial;
  //
  // const factory RoutesState.loaded(PaginatedList<Routes> routes, int? schoolId) =
  // Loaded;
  //
  // const factory RoutesState.error(String message) = Error;
  //
  // const factory RoutesState.empty(int? schoolId) =
  // Empty;

  const factory RoutesState({
    @Default(BlocStatus.initial) BlocStatus status,
    required PaginatedList<Routes> routes,
    required int? schoolId,
    required String? errorMessage,
    required PagedDataTableController<String, Routes> tableController,
  }) = _RoutesState;

  factory RoutesState.initial() => RoutesState(
    status: BlocStatus.initial,
    routes: PaginatedList<Routes>(items: []),
    schoolId: null,
    errorMessage: null,
    tableController: PagedDataTableController<String, Routes>(),
  );
}
