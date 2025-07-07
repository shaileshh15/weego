part of 'routes_bloc.dart';

@freezed
sealed class RoutesEvent with _$RoutesEvent {
  const factory RoutesEvent.started() = _Started;
  const factory RoutesEvent.getRoutes(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String? sortBy,
      bool sortDescending) = _GetRoutes;
  // assign auto route event
  const factory RoutesEvent.autoGenerateRoute() = _AutoGenerateRoute;
}
