part of 'vehicle_bloc.dart';

@freezed
sealed class VehicleEvent with _$VehicleEvent {
  const factory VehicleEvent.started() = _Started;

  const factory VehicleEvent.getVehicles(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String withoutRoute,
      String withDriverAttendee,
      String? sortBy,
      bool sortDescending) = _GetVehicles;

  const factory VehicleEvent.deleteVehicle(int vehicleId) = _DeleteVehicle;
}