part of 'rides_bloc.dart';

@freezed
sealed class RidesState with _$RidesState {
  const factory RidesState.initial() = Initial;

  const factory RidesState.loaded(PaginatedList<Trip> rides) =
  Loaded;

  const factory RidesState.error(String message) = Error;

  const factory RidesState.empty(int? schoolId) =
  Empty;
}
