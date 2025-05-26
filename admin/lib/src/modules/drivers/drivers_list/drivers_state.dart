part of 'drivers_bloc.dart';

@freezed
class DriversState with _$DriversState {
  const factory DriversState.initial() = _Initial;

  const factory DriversState.loaded(PaginatedList<Driver> drivers, int? schoolId) =
  _Loaded;

  const factory DriversState.error(String message) = _Error;

  const factory DriversState.empty(int? schoolId) =
  _Empty;
}
