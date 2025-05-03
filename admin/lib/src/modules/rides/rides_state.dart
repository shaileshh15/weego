part of 'rides_bloc.dart';

@freezed
class RidesState with _$RidesState {
  const factory RidesState.initial() = _Initial;

  const factory RidesState.loaded(PaginatedList<Ride> students) =
  _Loaded;

  const factory RidesState.error(String message) = _Error;

  const factory RidesState.empty(int? schoolId) =
  _Empty;
}
