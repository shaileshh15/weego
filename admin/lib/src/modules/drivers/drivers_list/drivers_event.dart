part of 'drivers_bloc.dart';

@freezed
sealed class DriversEvent with _$DriversEvent {
  const factory DriversEvent.started() = _Started;
  const factory DriversEvent.getDrivers(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String? sortBy,
      bool sortDescending) = _GetDrivers;

  const factory DriversEvent.deleteDriver(
      int driverId) = _DeleteDriver;
}
