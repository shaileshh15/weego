part of 'drivers_bloc.dart';

@freezed
sealed class DriversState with _$DriversState {
  const factory DriversState.initial() = DriversStateInitial;

  const factory DriversState.loaded(PaginatedList<Driver> drivers, int? schoolId) =
  DriversStateLoaded;

  const factory DriversState.error(String message) = DriversStateError;

  const factory DriversState.empty(int? schoolId) =
  DriversStateEmpty;
}
