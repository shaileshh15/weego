part of 'vehicle_bloc.dart';

@freezed
sealed class VehicleState with _$VehicleState {
  const factory VehicleState.initial() = Initial;

  const factory VehicleState.loaded(PaginatedList<Vehicle> vehicles, int? schoolId) = Loaded;

  const factory VehicleState.error(String message) = Error;

  const factory VehicleState.empty(int? schoolId) =
  Empty;
}
