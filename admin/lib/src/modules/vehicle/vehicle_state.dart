part of 'vehicle_bloc.dart';

@freezed
class VehicleState with _$VehicleState {
  const factory VehicleState.initial() = _Initial;

  const factory VehicleState.loaded(PaginatedList<Vehicle> vehicles, int? schoolId) = _Loaded;

  const factory VehicleState.error(String message) = _Error;

  const factory VehicleState.empty(int? schoolId) =
  _Empty;
}
